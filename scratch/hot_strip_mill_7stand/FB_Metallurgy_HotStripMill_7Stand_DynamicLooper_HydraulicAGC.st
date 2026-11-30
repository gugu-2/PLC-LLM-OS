FUNCTION_BLOCK FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC
(*
 ===================================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE — HOT STEEL ROLLING MILL DIVISION
  MODULE: 7-STAND TANDEM HOT STRIP FINISHING MILL ADVANCED PROCESS CONTROL & SAFETY CONTROLLER
  STANDS: F1, F2, F3, F4, F5, F6, F7 (4-HIGH CONTINUOUS FINISHING TRAIN)
  SUBSYSTEMS INTEGRATED:
   - HIGH-SPEED HYDRAULIC AUTOMATIC GAUGE CONTROL (HAGC) WITH BISRA MILL SPRING OBSERVER
   - HIGH-PRECISION DYNAMIC INTER-STAND LOOPERS (LOOPERS 1 TO 6) POSITION & STRIP TENSION MIMO CONTROL
   - 2D FINITE-DIFFERENCE WORK ROLL THERMAL CROWN, ROLL EXPANSION & WEAR PROFILE ESTIMATION
   - CONTINUOUS HYDRAULIC WORK ROLL BENDING & CVC PROFILE OPTIMIZATION (LEGENDRE C2/C4 DECOMPOSITION)
   - MULTI-ZONE INTER-STAND DESCALING & STRIP RUNOUT TABLE COOLING FLOW CONTROL
   - 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) FOR GAMMA-RAY THICKNESS, LOAD CELLS, TENSION & PYROMETERS
   - MULTIVARIABLE RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT
   - DISCRETE-TIME STATE-SPACE ESTIMATION (14x14 A, B, C, D MATRICES)
   - ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX (HH, H, L, LL, HYSTERESIS, PRIORITY ESCALATION)
   - ISO 13849-1 CATEGORY 4 PL e SAFETY DUAL-CHANNEL INTERLOCKS (<15 ms FAST GAP OPENING)
   - 16-STAGE DETERMINISTIC PACKML FINITE STATE MACHINE (ISA-TR88.00.02 COMPLIANT)
   - REAL-TIME 50-COIL STATISTICAL PROCESS CONTROL (SPC) Cp/Cpk CALCULATOR & BIT-PACKED TELEMETRY
 ===================================================================================================
*)

VAR_INPUT
    (* --- EXECUTION TIMING & SYSTEM TIME BASE --- *)
    bEnable                     : BOOL := FALSE;      (* Master Function Block Enable Signal [binary: 0=Disabled, 1=Enabled] *)
    bReset                      : BOOL := FALSE;      (* Master Synchronous Reset Signal [binary: 0=Run, 1=Reset] *)
    fCycleTime_dt               : REAL := 0.002;      (* PLC Deterministic Scan Cycle Time Period [s] (e.g. 0.002 s = 2.0 ms) *)
    bMillMasterClockPulse       : BOOL := FALSE;      (* Synchronized Mill Master Clock Pulse for High-Speed Sampling [binary] *)

    (* --- SAFETY INSTRUMENTED SYSTEM (SIS / SIF) DUAL-CHANNEL CONTACTS (ISO 13849-1 CAT 4 PL e) --- *)
    bSafetyEmergencyStop_ChA    : BOOL := TRUE;       (* Hardwired E-Stop Pushbutton Line A [binary: 0=Tripped, 1=Healthy] *)
    bSafetyEmergencyStop_ChB    : BOOL := TRUE;       (* Hardwired E-Stop Pushbutton Line B [binary: 0=Tripped, 1=Healthy] *)
    bSafetyGatesClosed_ChA      : BOOL := TRUE;       (* Mill Stand Cell Perimeter Interlock Gate Line A [binary: 0=Open, 1=Closed] *)
    bSafetyGatesClosed_ChB      : BOOL := TRUE;       (* Mill Stand Cell Perimeter Interlock Gate Line B [binary: 0=Open, 1=Closed] *)
    bHydraulicAccumOk_ChA       : BOOL := TRUE;       (* Emergency Gap Open Accumulator Pressure Sensor Line A [binary: 0=Low, 1=OK] *)
    bHydraulicAccumOk_ChB       : BOOL := TRUE;       (* Emergency Gap Open Accumulator Pressure Sensor Line B [binary: 0=Low, 1=OK] *)
    bStripCobbleTrip_ChA        : BOOL := FALSE;      (* High-Speed Radar / Optical Strip Cobble Detector Line A [binary: 1=Cobble] *)
    bStripCobbleTrip_ChB        : BOOL := FALSE;      (* High-Speed Radar / Optical Strip Cobble Detector Line B [binary: 1=Cobble] *)
    bRollBiteJamTrip_ChA        : BOOL := FALSE;      (* Roll Bite Mechanical Overload Fast Interlock Line A [binary: 1=Jam] *)
    bRollBiteJamTrip_ChB        : BOOL := FALSE;      (* Roll Bite Mechanical Overload Fast Interlock Line B [binary: 1=Jam] *)

    (* --- PACKML FSM OPERATOR & SUPERVISORY COMMANDS --- *)
    bCmdPackML_Start            : BOOL := FALSE;      (* PackML Operator Start Command Pulse [binary: 1=Start] *)
    bCmdPackML_Stop             : BOOL := FALSE;      (* PackML Operator Controlled Stop Command Pulse [binary: 1=Stop] *)
    bCmdPackML_Reset            : BOOL := FALSE;      (* PackML Fault Reset Command Pulse [binary: 1=Reset] *)
    bCmdPackML_Abort            : BOOL := FALSE;      (* PackML Emergency Abort Command Pulse [binary: 1=Abort] *)
    bCmdPackML_Clear            : BOOL := FALSE;      (* PackML Clear Abort State Command Pulse [binary: 1=Clear] *)
    bCmdPackML_Hold             : BOOL := FALSE;      (* PackML Process Hold Command Pulse [binary: 1=Hold] *)
    bCmdPackML_Unhold           : BOOL := FALSE;      (* PackML Process Resume / Unhold Command Pulse [binary: 1=Unhold] *)
    bCmdPackML_Suspend          : BOOL := FALSE;      (* PackML Starved/Blocked Suspend Command Pulse [binary: 1=Suspend] *)
    bCmdPackML_Unsuspend        : BOOL := FALSE;      (* PackML Process Unsuspend Command Pulse [binary: 1=Unsuspend] *)
    bCmdAutoThreadEnable        : BOOL := FALSE;      (* Strip Automatic Head Threading Sequencer Enable [binary: 1=Enable] *)
    bCmdAutoTailoutEnable       : BOOL := FALSE;      (* Strip Automatic Tail Unthreading Sequencer Enable [binary: 1=Enable] *)
    bCmdFastGapCalibrate        : BOOL := FALSE;      (* Mill Stand Zero Calibration & Kiss Roll Routine Trigger [binary: 1=Cal] *)

    (* --- PRODUCT METALLURGICAL & TARGET ROLLING REFERENCES --- *)
    fRefExitThickness           : REAL := 2.500;      (* Nominal Target Exit Strip Finished Thickness [mm] (Range: 1.20 to 25.40 mm) *)
    fRefExitWidth               : REAL := 1250.0;     (* Nominal Target Exit Strip Finished Width [mm] (Range: 800.0 to 2200.0 mm) *)
    fRefFinishingTemp_FDT       : REAL := 890.0;      (* Target Finishing Delivery Temperature FDT [deg C] (Range: 820.0 to 980.0 deg C) *)
    fRefStripTargetCrown_C2     : REAL := 45.0;       (* Target Strip Centerline Parabolic Profile Crown C2 [um] (Range: 10.0 to 120.0 um) *)
    fRefStripTargetFlatness     : REAL := 0.0;        (* Target Strip Residual Differential Elongation Flatness [I-unit] (-20 to +20) *)
    fRefMasterMillSpeed         : REAL := 12.5;       (* Master Line Speed Reference at F7 Exit [m/s] (Range: 2.0 to 24.0 m/s) *)
    fSteelGradeCarbonContent    : REAL := 0.18;       (* Strip Chemical Composition Carbon Content [%] (Range: 0.02 to 0.85 %) *)
    fSteelGradeFlowStressBase   : REAL := 185.0;      (* Strip Hot Flow Stress Model Calibration Constant Base [MPa] (Range: 80 to 450 MPa) *)
    fStripElasticModulusHot     : REAL := 115000.0;   (* Strip Youngs Modulus at Hot Rolling Temp [MPa] (Range: 90000 to 140000 MPa) *)
    fStripDensityHot            : REAL := 7650.0;     (* Strip Volumetric Density at Hot Temp [kg/m3] (Range: 7500 to 7850 kg/m3) *)

    (* --- ENTRY REVERSING R2 TRANSFER BAR SENSOR SIGNALS --- *)
    fEntryBarThickness_R2       : REAL := 38.5;       (* Incoming Transfer Bar Thickness from Roughing Mill R2 [mm] (Range: 25.0 to 60.0 mm) *)
    fEntryBarWidth_R2           : REAL := 1255.0;     (* Incoming Transfer Bar Measured Width [mm] (Range: 800.0 to 2220.0 mm) *)
    fEntryBarTemp_R2            : REAL := 1045.0;     (* Incoming Transfer Bar Measured Temperature [deg C] (Range: 980.0 to 1150.0 deg C) *)
    fEntryBarSpeed_R2           : REAL := 1.25;       (* Incoming Transfer Bar Linear Velocity [m/s] (Range: 0.5 to 3.5 m/s) *)
    bEntryBarPresenceDetected   : BOOL := FALSE;      (* Optical Pyrometer / Hot Metal Detector HMD 0 Entry Detection [binary] *)

    (* --- STAND F1 PRIMARY SENSORS & ACTUATOR FEEDBACKS --- *)
    fF1_RollForceLoadCell_DS   : REAL := 14500.0;    (* Stand F1 Drive-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF1_RollForceLoadCell_OS   : REAL := 14620.0;    (* Stand F1 Operator-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF1_CylinderLVDT_Pos_DS    : REAL := 12.450;     (* Stand F1 Drive-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF1_CylinderLVDT_Pos_OS    : REAL := 12.485;     (* Stand F1 Operator-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF1_CylPressure_Cap_DS     : REAL := 210.5;      (* Stand F1 DS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF1_CylPressure_Rod_DS     : REAL := 45.2;       (* Stand F1 DS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF1_CylPressure_Cap_OS     : REAL := 211.8;      (* Stand F1 OS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF1_CylPressure_Rod_OS     : REAL := 46.0;       (* Stand F1 OS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF1_MainMotorSpeedFeedback : REAL := 220.5;      (* Stand F1 Main Drive Synchronous Motor Speed Feedback [rpm] (0 to 1200 rpm) *)
    fF1_MainMotorTorqueFeedback: REAL := 185.4;      (* Stand F1 Main Drive Motor Measured Shaft Torque [kNm] (0 to 600 kNm) *)
    fF1_WorkRollBendingPress_DS: REAL := 125.0;      (* Stand F1 Work Roll Hydraulic Bending Cylinder DS Pressure [bar] (0 to 280 bar) *)
    fF1_WorkRollBendingPress_OS: REAL := 125.5;      (* Stand F1 Work Roll Hydraulic Bending Cylinder OS Pressure [bar] (0 to 280 bar) *)
    fF1_WorkRollShiftPosition  : REAL := 0.0;        (* Stand F1 Continuous Variable Crown CVC Roll Shifting Position [mm] (-200 to +200 mm) *)
    fF1_RollCoolingWaterFlow   : REAL := 420.0;      (* Stand F1 Work Roll High-Pressure Cooling Water Total Flow [m3/h] (0 to 800 m3/h) *)
    fF1_RollCoolingWaterTemp   : REAL := 28.5;       (* Stand F1 Work Roll Cooling Water Header Inlet Temperature [deg C] (10 to 50 deg C) *)
    fF1_WorkRollSurfaceTemp_DS : REAL := 78.4;       (* Stand F1 Work Roll Barrel Surface Infrared Temp DS [deg C] (20 to 150 deg C) *)
    fF1_WorkRollSurfaceTemp_OS : REAL := 79.1;       (* Stand F1 Work Roll Barrel Surface Infrared Temp OS [deg C] (20 to 150 deg C) *)
    bF1_StripPresenceHMD       : BOOL := FALSE;      (* Stand F1 Hot Metal Detector HMD Inter-Stand Optical Trigger [binary] *)

    (* --- STAND F2 PRIMARY SENSORS & ACTUATOR FEEDBACKS --- *)
    fF2_RollForceLoadCell_DS   : REAL := 14500.0;    (* Stand F2 Drive-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF2_RollForceLoadCell_OS   : REAL := 14620.0;    (* Stand F2 Operator-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF2_CylinderLVDT_Pos_DS    : REAL := 12.450;     (* Stand F2 Drive-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF2_CylinderLVDT_Pos_OS    : REAL := 12.485;     (* Stand F2 Operator-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF2_CylPressure_Cap_DS     : REAL := 210.5;      (* Stand F2 DS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF2_CylPressure_Rod_DS     : REAL := 45.2;       (* Stand F2 DS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF2_CylPressure_Cap_OS     : REAL := 211.8;      (* Stand F2 OS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF2_CylPressure_Rod_OS     : REAL := 46.0;       (* Stand F2 OS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF2_MainMotorSpeedFeedback : REAL := 220.5;      (* Stand F2 Main Drive Synchronous Motor Speed Feedback [rpm] (0 to 1200 rpm) *)
    fF2_MainMotorTorqueFeedback: REAL := 185.4;      (* Stand F2 Main Drive Motor Measured Shaft Torque [kNm] (0 to 600 kNm) *)
    fF2_WorkRollBendingPress_DS: REAL := 125.0;      (* Stand F2 Work Roll Hydraulic Bending Cylinder DS Pressure [bar] (0 to 280 bar) *)
    fF2_WorkRollBendingPress_OS: REAL := 125.5;      (* Stand F2 Work Roll Hydraulic Bending Cylinder OS Pressure [bar] (0 to 280 bar) *)
    fF2_WorkRollShiftPosition  : REAL := 0.0;        (* Stand F2 Continuous Variable Crown CVC Roll Shifting Position [mm] (-200 to +200 mm) *)
    fF2_RollCoolingWaterFlow   : REAL := 420.0;      (* Stand F2 Work Roll High-Pressure Cooling Water Total Flow [m3/h] (0 to 800 m3/h) *)
    fF2_RollCoolingWaterTemp   : REAL := 28.5;       (* Stand F2 Work Roll Cooling Water Header Inlet Temperature [deg C] (10 to 50 deg C) *)
    fF2_WorkRollSurfaceTemp_DS : REAL := 78.4;       (* Stand F2 Work Roll Barrel Surface Infrared Temp DS [deg C] (20 to 150 deg C) *)
    fF2_WorkRollSurfaceTemp_OS : REAL := 79.1;       (* Stand F2 Work Roll Barrel Surface Infrared Temp OS [deg C] (20 to 150 deg C) *)
    bF2_StripPresenceHMD       : BOOL := FALSE;      (* Stand F2 Hot Metal Detector HMD Inter-Stand Optical Trigger [binary] *)

    (* --- STAND F3 PRIMARY SENSORS & ACTUATOR FEEDBACKS --- *)
    fF3_RollForceLoadCell_DS   : REAL := 14500.0;    (* Stand F3 Drive-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF3_RollForceLoadCell_OS   : REAL := 14620.0;    (* Stand F3 Operator-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF3_CylinderLVDT_Pos_DS    : REAL := 12.450;     (* Stand F3 Drive-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF3_CylinderLVDT_Pos_OS    : REAL := 12.485;     (* Stand F3 Operator-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF3_CylPressure_Cap_DS     : REAL := 210.5;      (* Stand F3 DS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF3_CylPressure_Rod_DS     : REAL := 45.2;       (* Stand F3 DS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF3_CylPressure_Cap_OS     : REAL := 211.8;      (* Stand F3 OS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF3_CylPressure_Rod_OS     : REAL := 46.0;       (* Stand F3 OS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF3_MainMotorSpeedFeedback : REAL := 220.5;      (* Stand F3 Main Drive Synchronous Motor Speed Feedback [rpm] (0 to 1200 rpm) *)
    fF3_MainMotorTorqueFeedback: REAL := 185.4;      (* Stand F3 Main Drive Motor Measured Shaft Torque [kNm] (0 to 600 kNm) *)
    fF3_WorkRollBendingPress_DS: REAL := 125.0;      (* Stand F3 Work Roll Hydraulic Bending Cylinder DS Pressure [bar] (0 to 280 bar) *)
    fF3_WorkRollBendingPress_OS: REAL := 125.5;      (* Stand F3 Work Roll Hydraulic Bending Cylinder OS Pressure [bar] (0 to 280 bar) *)
    fF3_WorkRollShiftPosition  : REAL := 0.0;        (* Stand F3 Continuous Variable Crown CVC Roll Shifting Position [mm] (-200 to +200 mm) *)
    fF3_RollCoolingWaterFlow   : REAL := 420.0;      (* Stand F3 Work Roll High-Pressure Cooling Water Total Flow [m3/h] (0 to 800 m3/h) *)
    fF3_RollCoolingWaterTemp   : REAL := 28.5;       (* Stand F3 Work Roll Cooling Water Header Inlet Temperature [deg C] (10 to 50 deg C) *)
    fF3_WorkRollSurfaceTemp_DS : REAL := 78.4;       (* Stand F3 Work Roll Barrel Surface Infrared Temp DS [deg C] (20 to 150 deg C) *)
    fF3_WorkRollSurfaceTemp_OS : REAL := 79.1;       (* Stand F3 Work Roll Barrel Surface Infrared Temp OS [deg C] (20 to 150 deg C) *)
    bF3_StripPresenceHMD       : BOOL := FALSE;      (* Stand F3 Hot Metal Detector HMD Inter-Stand Optical Trigger [binary] *)

    (* --- STAND F4 PRIMARY SENSORS & ACTUATOR FEEDBACKS --- *)
    fF4_RollForceLoadCell_DS   : REAL := 14500.0;    (* Stand F4 Drive-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF4_RollForceLoadCell_OS   : REAL := 14620.0;    (* Stand F4 Operator-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF4_CylinderLVDT_Pos_DS    : REAL := 12.450;     (* Stand F4 Drive-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF4_CylinderLVDT_Pos_OS    : REAL := 12.485;     (* Stand F4 Operator-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF4_CylPressure_Cap_DS     : REAL := 210.5;      (* Stand F4 DS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF4_CylPressure_Rod_DS     : REAL := 45.2;       (* Stand F4 DS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF4_CylPressure_Cap_OS     : REAL := 211.8;      (* Stand F4 OS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF4_CylPressure_Rod_OS     : REAL := 46.0;       (* Stand F4 OS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF4_MainMotorSpeedFeedback : REAL := 220.5;      (* Stand F4 Main Drive Synchronous Motor Speed Feedback [rpm] (0 to 1200 rpm) *)
    fF4_MainMotorTorqueFeedback: REAL := 185.4;      (* Stand F4 Main Drive Motor Measured Shaft Torque [kNm] (0 to 600 kNm) *)
    fF4_WorkRollBendingPress_DS: REAL := 125.0;      (* Stand F4 Work Roll Hydraulic Bending Cylinder DS Pressure [bar] (0 to 280 bar) *)
    fF4_WorkRollBendingPress_OS: REAL := 125.5;      (* Stand F4 Work Roll Hydraulic Bending Cylinder OS Pressure [bar] (0 to 280 bar) *)
    fF4_WorkRollShiftPosition  : REAL := 0.0;        (* Stand F4 Continuous Variable Crown CVC Roll Shifting Position [mm] (-200 to +200 mm) *)
    fF4_RollCoolingWaterFlow   : REAL := 420.0;      (* Stand F4 Work Roll High-Pressure Cooling Water Total Flow [m3/h] (0 to 800 m3/h) *)
    fF4_RollCoolingWaterTemp   : REAL := 28.5;       (* Stand F4 Work Roll Cooling Water Header Inlet Temperature [deg C] (10 to 50 deg C) *)
    fF4_WorkRollSurfaceTemp_DS : REAL := 78.4;       (* Stand F4 Work Roll Barrel Surface Infrared Temp DS [deg C] (20 to 150 deg C) *)
    fF4_WorkRollSurfaceTemp_OS : REAL := 79.1;       (* Stand F4 Work Roll Barrel Surface Infrared Temp OS [deg C] (20 to 150 deg C) *)
    bF4_StripPresenceHMD       : BOOL := FALSE;      (* Stand F4 Hot Metal Detector HMD Inter-Stand Optical Trigger [binary] *)

    (* --- STAND F5 PRIMARY SENSORS & ACTUATOR FEEDBACKS --- *)
    fF5_RollForceLoadCell_DS   : REAL := 14500.0;    (* Stand F5 Drive-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF5_RollForceLoadCell_OS   : REAL := 14620.0;    (* Stand F5 Operator-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF5_CylinderLVDT_Pos_DS    : REAL := 12.450;     (* Stand F5 Drive-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF5_CylinderLVDT_Pos_OS    : REAL := 12.485;     (* Stand F5 Operator-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF5_CylPressure_Cap_DS     : REAL := 210.5;      (* Stand F5 DS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF5_CylPressure_Rod_DS     : REAL := 45.2;       (* Stand F5 DS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF5_CylPressure_Cap_OS     : REAL := 211.8;      (* Stand F5 OS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF5_CylPressure_Rod_OS     : REAL := 46.0;       (* Stand F5 OS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF5_MainMotorSpeedFeedback : REAL := 220.5;      (* Stand F5 Main Drive Synchronous Motor Speed Feedback [rpm] (0 to 1200 rpm) *)
    fF5_MainMotorTorqueFeedback: REAL := 185.4;      (* Stand F5 Main Drive Motor Measured Shaft Torque [kNm] (0 to 600 kNm) *)
    fF5_WorkRollBendingPress_DS: REAL := 125.0;      (* Stand F5 Work Roll Hydraulic Bending Cylinder DS Pressure [bar] (0 to 280 bar) *)
    fF5_WorkRollBendingPress_OS: REAL := 125.5;      (* Stand F5 Work Roll Hydraulic Bending Cylinder OS Pressure [bar] (0 to 280 bar) *)
    fF5_WorkRollShiftPosition  : REAL := 0.0;        (* Stand F5 Continuous Variable Crown CVC Roll Shifting Position [mm] (-200 to +200 mm) *)
    fF5_RollCoolingWaterFlow   : REAL := 420.0;      (* Stand F5 Work Roll High-Pressure Cooling Water Total Flow [m3/h] (0 to 800 m3/h) *)
    fF5_RollCoolingWaterTemp   : REAL := 28.5;       (* Stand F5 Work Roll Cooling Water Header Inlet Temperature [deg C] (10 to 50 deg C) *)
    fF5_WorkRollSurfaceTemp_DS : REAL := 78.4;       (* Stand F5 Work Roll Barrel Surface Infrared Temp DS [deg C] (20 to 150 deg C) *)
    fF5_WorkRollSurfaceTemp_OS : REAL := 79.1;       (* Stand F5 Work Roll Barrel Surface Infrared Temp OS [deg C] (20 to 150 deg C) *)
    bF5_StripPresenceHMD       : BOOL := FALSE;      (* Stand F5 Hot Metal Detector HMD Inter-Stand Optical Trigger [binary] *)

    (* --- STAND F6 PRIMARY SENSORS & ACTUATOR FEEDBACKS --- *)
    fF6_RollForceLoadCell_DS   : REAL := 14500.0;    (* Stand F6 Drive-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF6_RollForceLoadCell_OS   : REAL := 14620.0;    (* Stand F6 Operator-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF6_CylinderLVDT_Pos_DS    : REAL := 12.450;     (* Stand F6 Drive-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF6_CylinderLVDT_Pos_OS    : REAL := 12.485;     (* Stand F6 Operator-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF6_CylPressure_Cap_DS     : REAL := 210.5;      (* Stand F6 DS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF6_CylPressure_Rod_DS     : REAL := 45.2;       (* Stand F6 DS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF6_CylPressure_Cap_OS     : REAL := 211.8;      (* Stand F6 OS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF6_CylPressure_Rod_OS     : REAL := 46.0;       (* Stand F6 OS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF6_MainMotorSpeedFeedback : REAL := 220.5;      (* Stand F6 Main Drive Synchronous Motor Speed Feedback [rpm] (0 to 1200 rpm) *)
    fF6_MainMotorTorqueFeedback: REAL := 185.4;      (* Stand F6 Main Drive Motor Measured Shaft Torque [kNm] (0 to 600 kNm) *)
    fF6_WorkRollBendingPress_DS: REAL := 125.0;      (* Stand F6 Work Roll Hydraulic Bending Cylinder DS Pressure [bar] (0 to 280 bar) *)
    fF6_WorkRollBendingPress_OS: REAL := 125.5;      (* Stand F6 Work Roll Hydraulic Bending Cylinder OS Pressure [bar] (0 to 280 bar) *)
    fF6_WorkRollShiftPosition  : REAL := 0.0;        (* Stand F6 Continuous Variable Crown CVC Roll Shifting Position [mm] (-200 to +200 mm) *)
    fF6_RollCoolingWaterFlow   : REAL := 420.0;      (* Stand F6 Work Roll High-Pressure Cooling Water Total Flow [m3/h] (0 to 800 m3/h) *)
    fF6_RollCoolingWaterTemp   : REAL := 28.5;       (* Stand F6 Work Roll Cooling Water Header Inlet Temperature [deg C] (10 to 50 deg C) *)
    fF6_WorkRollSurfaceTemp_DS : REAL := 78.4;       (* Stand F6 Work Roll Barrel Surface Infrared Temp DS [deg C] (20 to 150 deg C) *)
    fF6_WorkRollSurfaceTemp_OS : REAL := 79.1;       (* Stand F6 Work Roll Barrel Surface Infrared Temp OS [deg C] (20 to 150 deg C) *)
    bF6_StripPresenceHMD       : BOOL := FALSE;      (* Stand F6 Hot Metal Detector HMD Inter-Stand Optical Trigger [binary] *)

    (* --- STAND F7 PRIMARY SENSORS & ACTUATOR FEEDBACKS --- *)
    fF7_RollForceLoadCell_DS   : REAL := 14500.0;    (* Stand F7 Drive-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF7_RollForceLoadCell_OS   : REAL := 14620.0;    (* Stand F7 Operator-Side Total Roll Force Load Cell [kN] (Range: 0 to 45000 kN) *)
    fF7_CylinderLVDT_Pos_DS    : REAL := 12.450;     (* Stand F7 Drive-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF7_CylinderLVDT_Pos_OS    : REAL := 12.485;     (* Stand F7 Operator-Side HAGC Cylinder High-Speed LVDT Position [mm] (0 to 60 mm) *)
    fF7_CylPressure_Cap_DS     : REAL := 210.5;      (* Stand F7 DS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF7_CylPressure_Rod_DS     : REAL := 45.2;       (* Stand F7 DS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF7_CylPressure_Cap_OS     : REAL := 211.8;      (* Stand F7 OS Cylinder Piston Cap Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF7_CylPressure_Rod_OS     : REAL := 46.0;       (* Stand F7 OS Cylinder Annular Rod Chamber Pressure [bar] (Range: 0 to 350 bar) *)
    fF7_MainMotorSpeedFeedback : REAL := 220.5;      (* Stand F7 Main Drive Synchronous Motor Speed Feedback [rpm] (0 to 1200 rpm) *)
    fF7_MainMotorTorqueFeedback: REAL := 185.4;      (* Stand F7 Main Drive Motor Measured Shaft Torque [kNm] (0 to 600 kNm) *)
    fF7_WorkRollBendingPress_DS: REAL := 125.0;      (* Stand F7 Work Roll Hydraulic Bending Cylinder DS Pressure [bar] (0 to 280 bar) *)
    fF7_WorkRollBendingPress_OS: REAL := 125.5;      (* Stand F7 Work Roll Hydraulic Bending Cylinder OS Pressure [bar] (0 to 280 bar) *)
    fF7_WorkRollShiftPosition  : REAL := 0.0;        (* Stand F7 Continuous Variable Crown CVC Roll Shifting Position [mm] (-200 to +200 mm) *)
    fF7_RollCoolingWaterFlow   : REAL := 420.0;      (* Stand F7 Work Roll High-Pressure Cooling Water Total Flow [m3/h] (0 to 800 m3/h) *)
    fF7_RollCoolingWaterTemp   : REAL := 28.5;       (* Stand F7 Work Roll Cooling Water Header Inlet Temperature [deg C] (10 to 50 deg C) *)
    fF7_WorkRollSurfaceTemp_DS : REAL := 78.4;       (* Stand F7 Work Roll Barrel Surface Infrared Temp DS [deg C] (20 to 150 deg C) *)
    fF7_WorkRollSurfaceTemp_OS : REAL := 79.1;       (* Stand F7 Work Roll Barrel Surface Infrared Temp OS [deg C] (20 to 150 deg C) *)
    bF7_StripPresenceHMD       : BOOL := FALSE;      (* Stand F7 Hot Metal Detector HMD Inter-Stand Optical Trigger [binary] *)

    (* --- INTER-STAND LOOPER L1 (STAND F1 TO F2) SENSORS --- *)
    fL1_LooperArmAngle         : REAL := 28.5;       (* Looper L1 Angular Position Absolute Resolver [deg] (Range: 0.0 to 45.0 deg) *)
    fL1_LooperHydPress_Cap     : REAL := 85.0;       (* Looper L1 Hydraulic Actuator Cap Pressure [bar] (Range: 0 to 210 bar) *)
    fL1_LooperHydPress_Rod     : REAL := 22.0;       (* Looper L1 Hydraulic Actuator Rod Pressure [bar] (Range: 0 to 210 bar) *)
    fL1_StripTensionLoadCell   : REAL := 62.5;       (* Looper L1 Roll Bearing Load Cell Strip Tension Feedback [kN] (0 to 250 kN) *)
    fL1_TargetSpecificTension  : REAL := 14.5;       (* Looper L1 Supervisory Target Specific Strip Tension [MPa] (5 to 40 MPa) *)
    fL1_TargetLooperAngle      : REAL := 28.0;       (* Looper L1 Target Strip Loop Storage Angular Angle [deg] (15 to 35 deg) *)

    (* --- INTER-STAND LOOPER L2 (STAND F2 TO F3) SENSORS --- *)
    fL2_LooperArmAngle         : REAL := 28.5;       (* Looper L2 Angular Position Absolute Resolver [deg] (Range: 0.0 to 45.0 deg) *)
    fL2_LooperHydPress_Cap     : REAL := 85.0;       (* Looper L2 Hydraulic Actuator Cap Pressure [bar] (Range: 0 to 210 bar) *)
    fL2_LooperHydPress_Rod     : REAL := 22.0;       (* Looper L2 Hydraulic Actuator Rod Pressure [bar] (Range: 0 to 210 bar) *)
    fL2_StripTensionLoadCell   : REAL := 62.5;       (* Looper L2 Roll Bearing Load Cell Strip Tension Feedback [kN] (0 to 250 kN) *)
    fL2_TargetSpecificTension  : REAL := 14.5;       (* Looper L2 Supervisory Target Specific Strip Tension [MPa] (5 to 40 MPa) *)
    fL2_TargetLooperAngle      : REAL := 28.0;       (* Looper L2 Target Strip Loop Storage Angular Angle [deg] (15 to 35 deg) *)

    (* --- INTER-STAND LOOPER L3 (STAND F3 TO F4) SENSORS --- *)
    fL3_LooperArmAngle         : REAL := 28.5;       (* Looper L3 Angular Position Absolute Resolver [deg] (Range: 0.0 to 45.0 deg) *)
    fL3_LooperHydPress_Cap     : REAL := 85.0;       (* Looper L3 Hydraulic Actuator Cap Pressure [bar] (Range: 0 to 210 bar) *)
    fL3_LooperHydPress_Rod     : REAL := 22.0;       (* Looper L3 Hydraulic Actuator Rod Pressure [bar] (Range: 0 to 210 bar) *)
    fL3_StripTensionLoadCell   : REAL := 62.5;       (* Looper L3 Roll Bearing Load Cell Strip Tension Feedback [kN] (0 to 250 kN) *)
    fL3_TargetSpecificTension  : REAL := 14.5;       (* Looper L3 Supervisory Target Specific Strip Tension [MPa] (5 to 40 MPa) *)
    fL3_TargetLooperAngle      : REAL := 28.0;       (* Looper L3 Target Strip Loop Storage Angular Angle [deg] (15 to 35 deg) *)

    (* --- INTER-STAND LOOPER L4 (STAND F4 TO F5) SENSORS --- *)
    fL4_LooperArmAngle         : REAL := 28.5;       (* Looper L4 Angular Position Absolute Resolver [deg] (Range: 0.0 to 45.0 deg) *)
    fL4_LooperHydPress_Cap     : REAL := 85.0;       (* Looper L4 Hydraulic Actuator Cap Pressure [bar] (Range: 0 to 210 bar) *)
    fL4_LooperHydPress_Rod     : REAL := 22.0;       (* Looper L4 Hydraulic Actuator Rod Pressure [bar] (Range: 0 to 210 bar) *)
    fL4_StripTensionLoadCell   : REAL := 62.5;       (* Looper L4 Roll Bearing Load Cell Strip Tension Feedback [kN] (0 to 250 kN) *)
    fL4_TargetSpecificTension  : REAL := 14.5;       (* Looper L4 Supervisory Target Specific Strip Tension [MPa] (5 to 40 MPa) *)
    fL4_TargetLooperAngle      : REAL := 28.0;       (* Looper L4 Target Strip Loop Storage Angular Angle [deg] (15 to 35 deg) *)

    (* --- INTER-STAND LOOPER L5 (STAND F5 TO F6) SENSORS --- *)
    fL5_LooperArmAngle         : REAL := 28.5;       (* Looper L5 Angular Position Absolute Resolver [deg] (Range: 0.0 to 45.0 deg) *)
    fL5_LooperHydPress_Cap     : REAL := 85.0;       (* Looper L5 Hydraulic Actuator Cap Pressure [bar] (Range: 0 to 210 bar) *)
    fL5_LooperHydPress_Rod     : REAL := 22.0;       (* Looper L5 Hydraulic Actuator Rod Pressure [bar] (Range: 0 to 210 bar) *)
    fL5_StripTensionLoadCell   : REAL := 62.5;       (* Looper L5 Roll Bearing Load Cell Strip Tension Feedback [kN] (0 to 250 kN) *)
    fL5_TargetSpecificTension  : REAL := 14.5;       (* Looper L5 Supervisory Target Specific Strip Tension [MPa] (5 to 40 MPa) *)
    fL5_TargetLooperAngle      : REAL := 28.0;       (* Looper L5 Target Strip Loop Storage Angular Angle [deg] (15 to 35 deg) *)

    (* --- INTER-STAND LOOPER L6 (STAND F6 TO F7) SENSORS --- *)
    fL6_LooperArmAngle         : REAL := 28.5;       (* Looper L6 Angular Position Absolute Resolver [deg] (Range: 0.0 to 45.0 deg) *)
    fL6_LooperHydPress_Cap     : REAL := 85.0;       (* Looper L6 Hydraulic Actuator Cap Pressure [bar] (Range: 0 to 210 bar) *)
    fL6_LooperHydPress_Rod     : REAL := 22.0;       (* Looper L6 Hydraulic Actuator Rod Pressure [bar] (Range: 0 to 210 bar) *)
    fL6_StripTensionLoadCell   : REAL := 62.5;       (* Looper L6 Roll Bearing Load Cell Strip Tension Feedback [kN] (0 to 250 kN) *)
    fL6_TargetSpecificTension  : REAL := 14.5;       (* Looper L6 Supervisory Target Specific Strip Tension [MPa] (5 to 40 MPa) *)
    fL6_TargetLooperAngle      : REAL := 28.0;       (* Looper L6 Target Strip Loop Storage Angular Angle [deg] (15 to 35 deg) *)

    (* --- 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR TRIADS --- *)
    (* Triad 1: Stand 7 Delivery Gamma-Ray Thickness Gauge Triad [mm] *)
    fTMR_ExitThickness_ChA      : REAL := 2.502;      (* Gamma Ray Thickness Gauge Head A Transducer [mm] (Range: 1.00 to 30.00 mm) *)
    fTMR_ExitThickness_ChB      : REAL := 2.498;      (* Gamma Ray Thickness Gauge Head B Transducer [mm] (Range: 1.00 to 30.00 mm) *)
    fTMR_ExitThickness_ChC      : REAL := 2.505;      (* Gamma Ray Thickness Gauge Head C Transducer [mm] (Range: 1.00 to 30.00 mm) *)
    bTMR_ExitThickHealthy_ChA   : BOOL := TRUE;       (* Gauge Head A Internal Diagnostic Status [binary: 0=Fault, 1=Healthy] *)
    bTMR_ExitThickHealthy_ChB   : BOOL := TRUE;       (* Gauge Head B Internal Diagnostic Status [binary: 0=Fault, 1=Healthy] *)
    bTMR_ExitThickHealthy_ChC   : BOOL := TRUE;       (* Gauge Head C Internal Diagnostic Status [binary: 0=Fault, 1=Healthy] *)

    (* Triad 2: Stand 4 Main Roll Force Load Cell Triad [kN] *)
    fTMR_F4_RollForce_ChA       : REAL := 28540.0;    (* Stand F4 Heavy Load Cell Channel A [kN] (Range: 0 to 50000 kN) *)
    fTMR_F4_RollForce_ChB       : REAL := 28510.0;    (* Stand F4 Heavy Load Cell Channel B [kN] (Range: 0 to 50000 kN) *)
    fTMR_F4_RollForce_ChC       : REAL := 28590.0;    (* Stand F4 Heavy Load Cell Channel C [kN] (Range: 0 to 50000 kN) *)
    bTMR_F4_ForceHealthy_ChA    : BOOL := TRUE;       (* Load Cell Channel A Diagnostic Health [binary: 0=Fault, 1=Healthy] *)
    bTMR_F4_ForceHealthy_ChB    : BOOL := TRUE;       (* Load Cell Channel B Diagnostic Health [binary: 0=Fault, 1=Healthy] *)
    bTMR_F4_ForceHealthy_ChC    : BOOL := TRUE;       (* Load Cell Channel C Diagnostic Health [binary: 0=Fault, 1=Healthy] *)

    (* Triad 3: Looper L3 Critical Inter-Stand Strip Tension Triad [kN] *)
    fTMR_L3_Tension_ChA         : REAL := 68.2;       (* Looper L3 Tension Transducer Channel A [kN] (Range: 0 to 250 kN) *)
    fTMR_L3_Tension_ChB         : REAL := 68.0;       (* Looper L3 Tension Transducer Channel B [kN] (Range: 0 to 250 kN) *)
    fTMR_L3_Tension_ChC         : REAL := 68.7;       (* Looper L3 Tension Transducer Channel C [kN] (Range: 0 to 250 kN) *)
    bTMR_L3_TensionHealthy_ChA  : BOOL := TRUE;       (* Tension Transducer Channel A Diagnostic Health [binary: 0=Fault, 1=Healthy] *)
    bTMR_L3_TensionHealthy_ChB  : BOOL := TRUE;       (* Tension Transducer Channel B Diagnostic Health [binary: 0=Fault, 1=Healthy] *)
    bTMR_L3_TensionHealthy_ChC  : BOOL := TRUE;       (* Tension Transducer Channel C Diagnostic Health [binary: 0=Fault, 1=Healthy] *)

    (* Triad 4: F7 Exit Finishing Delivery Pyrometer Triad [deg C] *)
    fTMR_ExitTempFDT_ChA        : REAL := 892.0;      (* F7 Exit Optical Ratio Pyrometer Head A [deg C] (Range: 600 to 1200 deg C) *)
    fTMR_ExitTempFDT_ChB        : REAL := 889.5;      (* F7 Exit Optical Ratio Pyrometer Head B [deg C] (Range: 600 to 1200 deg C) *)
    fTMR_ExitTempFDT_ChC        : REAL := 894.2;      (* F7 Exit Optical Ratio Pyrometer Head C [deg C] (Range: 600 to 1200 deg C) *)
    bTMR_ExitTempHealthy_ChA    : BOOL := TRUE;       (* Pyrometer Head A Signal Valid Flag [binary: 0=Fault, 1=Healthy] *)
    bTMR_ExitTempHealthy_ChB    : BOOL := TRUE;       (* Pyrometer Head B Signal Valid Flag [binary: 0=Fault, 1=Healthy] *)
    bTMR_ExitTempHealthy_ChC    : BOOL := TRUE;       (* Pyrometer Head C Signal Valid Flag [binary: 0=Fault, 1=Healthy] *)

    (* --- DESCALING & INTER-STAND STRIP SPRAY SYSTEM SENSORS --- *)
    fDescalingHeaderPressure    : REAL := 185.0;      (* Primary High-Pressure Descaler Header Water Pressure [bar] (0 to 250 bar) *)
    fDescalingHeaderFlow        : REAL := 650.0;      (* Primary High-Pressure Descaler Flow Rate [m3/h] (0 to 1200 m3/h) *)
    fInterstandSprayPress_F1F2  : REAL := 12.5;       (* Inter-Stand F1-F2 Strip Cooling Header Water Pressure [bar] (0 to 30 bar) *)
    fInterstandSprayPress_F2F3  : REAL := 12.0;       (* Inter-Stand F2-F3 Strip Cooling Header Water Pressure [bar] (0 to 30 bar) *)
    fInterstandSprayPress_F3F4  : REAL := 11.8;       (* Inter-Stand F3-F4 Strip Cooling Header Water Pressure [bar] (0 to 30 bar) *)
    fInterstandSprayPress_F4F5  : REAL := 11.5;       (* Inter-Stand F4-F5 Strip Cooling Header Water Pressure [bar] (0 to 30 bar) *)
    fInterstandSprayPress_F5F6  : REAL := 11.2;       (* Inter-Stand F5-F6 Strip Cooling Header Water Pressure [bar] (0 to 30 bar) *)
    fInterstandSprayPress_F6F7  : REAL := 10.8;       (* Inter-Stand F6-F7 Strip Cooling Header Water Pressure [bar] (0 to 30 bar) *)
    fExitLaserWidthMeasured     : REAL := 1251.2;     (* F7 Exit Laser Line Width Gauge Continuous Reading [mm] (800 to 2200 mm) *)
    fExitDopplerSpeedMeasured   : REAL := 12.52;      (* F7 Exit Non-Contact Optical Laser Doppler Speed [m/s] (0 to 25 m/s) *)
END_VAR

VAR_OUTPUT
    (* --- SAFETY & EMERGENCY INTERLOCK ACTUATION OUTPUTS --- *)
    bSIF_EmergencyGapTripActive : BOOL := FALSE;      (* SIS Fast Gap Emergency Open Solenoid Commanded [binary: 1=Trip Opened] *)
    bSIF_FastDumpSolenoidsActive: BOOL := FALSE;      (* Stand 1-7 HAGC Cylinder Fast Dump Valves De-energized [binary: 1=Dump] *)
    bSIF_MillEmergencyCoastActive: BOOL := FALSE;     (* Mill Main Drive Converter Emergency Fast Stop Interlock [binary] *)
    bSIF_SafetySystemHealthy    : BOOL := TRUE;       (* Overall Safety Instrumented System Cat 4 PL e Healthy Flag [binary] *)
    dwSIF_FaultDiagnosticCode   : DWORD := 16#00000000;(* Safety Trip Root Cause Bit-Packed Diagnostic Register [dword] *)

    (* --- STAND F1 TO F7 HAGC HYDRAULIC SERVO VALVE COMMANDS --- *)
    fF1_CmdServoValve_DS       : REAL := 0.0;        (* Stand F1 Drive-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF1_CmdServoValve_OS       : REAL := 0.0;        (* Stand F1 Operator-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF1_CmdRollGapPosition_DS  : REAL := 12.450;     (* Stand F1 DS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF1_CmdRollGapPosition_OS  : REAL := 12.485;     (* Stand F1 OS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF1_CmdMainMotorSpeedTrim  : REAL := 0.0;        (* Stand F1 Main Drive Speed Correction Trim Command [rpm] (-50 to +50 rpm) *)
    fF1_CmdWorkRollBending_DS  : REAL := 120.0;      (* Stand F1 Work Roll Bending Cylinder DS Setpoint [bar] (0 to 280 bar) *)
    fF1_CmdWorkRollBending_OS  : REAL := 120.0;      (* Stand F1 Work Roll Bending Cylinder OS Setpoint [bar] (0 to 280 bar) *)
    fF1_CmdWorkRollShiftPos    : REAL := 0.0;        (* Stand F1 CVC Work Roll Axial Shifting Setpoint Command [mm] (-200 to +200 mm) *)
    fF1_CmdRollCoolingValvePct : REAL := 65.0;       (* Stand F1 Work Roll Cooling Header Modulating Valve [%] (0 to 100 %) *)
    fF1_CalculatedExitThick_h  : REAL := 2.500;      (* Stand F1 BISRA Gauge Meter Estimated Exit Thickness [mm] (1.0 to 35.0 mm) *)
    fF1_TotalRollForce_kN      : REAL := 29120.0;    (* Stand F1 Summed Actual Total Roll Separating Force [kN] (0 to 50000 kN) *)
    fF1_RollGapEccentricityComp: REAL := 0.0;        (* Stand F1 Backup Roll Eccentricity Real-Time Gap Offset [um] (-150 to +150 um) *)

    fF2_CmdServoValve_DS       : REAL := 0.0;        (* Stand F2 Drive-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF2_CmdServoValve_OS       : REAL := 0.0;        (* Stand F2 Operator-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF2_CmdRollGapPosition_DS  : REAL := 12.450;     (* Stand F2 DS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF2_CmdRollGapPosition_OS  : REAL := 12.485;     (* Stand F2 OS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF2_CmdMainMotorSpeedTrim  : REAL := 0.0;        (* Stand F2 Main Drive Speed Correction Trim Command [rpm] (-50 to +50 rpm) *)
    fF2_CmdWorkRollBending_DS  : REAL := 120.0;      (* Stand F2 Work Roll Bending Cylinder DS Setpoint [bar] (0 to 280 bar) *)
    fF2_CmdWorkRollBending_OS  : REAL := 120.0;      (* Stand F2 Work Roll Bending Cylinder OS Setpoint [bar] (0 to 280 bar) *)
    fF2_CmdWorkRollShiftPos    : REAL := 0.0;        (* Stand F2 CVC Work Roll Axial Shifting Setpoint Command [mm] (-200 to +200 mm) *)
    fF2_CmdRollCoolingValvePct : REAL := 65.0;       (* Stand F2 Work Roll Cooling Header Modulating Valve [%] (0 to 100 %) *)
    fF2_CalculatedExitThick_h  : REAL := 2.500;      (* Stand F2 BISRA Gauge Meter Estimated Exit Thickness [mm] (1.0 to 35.0 mm) *)
    fF2_TotalRollForce_kN      : REAL := 29120.0;    (* Stand F2 Summed Actual Total Roll Separating Force [kN] (0 to 50000 kN) *)
    fF2_RollGapEccentricityComp: REAL := 0.0;        (* Stand F2 Backup Roll Eccentricity Real-Time Gap Offset [um] (-150 to +150 um) *)

    fF3_CmdServoValve_DS       : REAL := 0.0;        (* Stand F3 Drive-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF3_CmdServoValve_OS       : REAL := 0.0;        (* Stand F3 Operator-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF3_CmdRollGapPosition_DS  : REAL := 12.450;     (* Stand F3 DS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF3_CmdRollGapPosition_OS  : REAL := 12.485;     (* Stand F3 OS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF3_CmdMainMotorSpeedTrim  : REAL := 0.0;        (* Stand F3 Main Drive Speed Correction Trim Command [rpm] (-50 to +50 rpm) *)
    fF3_CmdWorkRollBending_DS  : REAL := 120.0;      (* Stand F3 Work Roll Bending Cylinder DS Setpoint [bar] (0 to 280 bar) *)
    fF3_CmdWorkRollBending_OS  : REAL := 120.0;      (* Stand F3 Work Roll Bending Cylinder OS Setpoint [bar] (0 to 280 bar) *)
    fF3_CmdWorkRollShiftPos    : REAL := 0.0;        (* Stand F3 CVC Work Roll Axial Shifting Setpoint Command [mm] (-200 to +200 mm) *)
    fF3_CmdRollCoolingValvePct : REAL := 65.0;       (* Stand F3 Work Roll Cooling Header Modulating Valve [%] (0 to 100 %) *)
    fF3_CalculatedExitThick_h  : REAL := 2.500;      (* Stand F3 BISRA Gauge Meter Estimated Exit Thickness [mm] (1.0 to 35.0 mm) *)
    fF3_TotalRollForce_kN      : REAL := 29120.0;    (* Stand F3 Summed Actual Total Roll Separating Force [kN] (0 to 50000 kN) *)
    fF3_RollGapEccentricityComp: REAL := 0.0;        (* Stand F3 Backup Roll Eccentricity Real-Time Gap Offset [um] (-150 to +150 um) *)

    fF4_CmdServoValve_DS       : REAL := 0.0;        (* Stand F4 Drive-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF4_CmdServoValve_OS       : REAL := 0.0;        (* Stand F4 Operator-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF4_CmdRollGapPosition_DS  : REAL := 12.450;     (* Stand F4 DS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF4_CmdRollGapPosition_OS  : REAL := 12.485;     (* Stand F4 OS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF4_CmdMainMotorSpeedTrim  : REAL := 0.0;        (* Stand F4 Main Drive Speed Correction Trim Command [rpm] (-50 to +50 rpm) *)
    fF4_CmdWorkRollBending_DS  : REAL := 120.0;      (* Stand F4 Work Roll Bending Cylinder DS Setpoint [bar] (0 to 280 bar) *)
    fF4_CmdWorkRollBending_OS  : REAL := 120.0;      (* Stand F4 Work Roll Bending Cylinder OS Setpoint [bar] (0 to 280 bar) *)
    fF4_CmdWorkRollShiftPos    : REAL := 0.0;        (* Stand F4 CVC Work Roll Axial Shifting Setpoint Command [mm] (-200 to +200 mm) *)
    fF4_CmdRollCoolingValvePct : REAL := 65.0;       (* Stand F4 Work Roll Cooling Header Modulating Valve [%] (0 to 100 %) *)
    fF4_CalculatedExitThick_h  : REAL := 2.500;      (* Stand F4 BISRA Gauge Meter Estimated Exit Thickness [mm] (1.0 to 35.0 mm) *)
    fF4_TotalRollForce_kN      : REAL := 29120.0;    (* Stand F4 Summed Actual Total Roll Separating Force [kN] (0 to 50000 kN) *)
    fF4_RollGapEccentricityComp: REAL := 0.0;        (* Stand F4 Backup Roll Eccentricity Real-Time Gap Offset [um] (-150 to +150 um) *)

    fF5_CmdServoValve_DS       : REAL := 0.0;        (* Stand F5 Drive-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF5_CmdServoValve_OS       : REAL := 0.0;        (* Stand F5 Operator-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF5_CmdRollGapPosition_DS  : REAL := 12.450;     (* Stand F5 DS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF5_CmdRollGapPosition_OS  : REAL := 12.485;     (* Stand F5 OS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF5_CmdMainMotorSpeedTrim  : REAL := 0.0;        (* Stand F5 Main Drive Speed Correction Trim Command [rpm] (-50 to +50 rpm) *)
    fF5_CmdWorkRollBending_DS  : REAL := 120.0;      (* Stand F5 Work Roll Bending Cylinder DS Setpoint [bar] (0 to 280 bar) *)
    fF5_CmdWorkRollBending_OS  : REAL := 120.0;      (* Stand F5 Work Roll Bending Cylinder OS Setpoint [bar] (0 to 280 bar) *)
    fF5_CmdWorkRollShiftPos    : REAL := 0.0;        (* Stand F5 CVC Work Roll Axial Shifting Setpoint Command [mm] (-200 to +200 mm) *)
    fF5_CmdRollCoolingValvePct : REAL := 65.0;       (* Stand F5 Work Roll Cooling Header Modulating Valve [%] (0 to 100 %) *)
    fF5_CalculatedExitThick_h  : REAL := 2.500;      (* Stand F5 BISRA Gauge Meter Estimated Exit Thickness [mm] (1.0 to 35.0 mm) *)
    fF5_TotalRollForce_kN      : REAL := 29120.0;    (* Stand F5 Summed Actual Total Roll Separating Force [kN] (0 to 50000 kN) *)
    fF5_RollGapEccentricityComp: REAL := 0.0;        (* Stand F5 Backup Roll Eccentricity Real-Time Gap Offset [um] (-150 to +150 um) *)

    fF6_CmdServoValve_DS       : REAL := 0.0;        (* Stand F6 Drive-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF6_CmdServoValve_OS       : REAL := 0.0;        (* Stand F6 Operator-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF6_CmdRollGapPosition_DS  : REAL := 12.450;     (* Stand F6 DS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF6_CmdRollGapPosition_OS  : REAL := 12.485;     (* Stand F6 OS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF6_CmdMainMotorSpeedTrim  : REAL := 0.0;        (* Stand F6 Main Drive Speed Correction Trim Command [rpm] (-50 to +50 rpm) *)
    fF6_CmdWorkRollBending_DS  : REAL := 120.0;      (* Stand F6 Work Roll Bending Cylinder DS Setpoint [bar] (0 to 280 bar) *)
    fF6_CmdWorkRollBending_OS  : REAL := 120.0;      (* Stand F6 Work Roll Bending Cylinder OS Setpoint [bar] (0 to 280 bar) *)
    fF6_CmdWorkRollShiftPos    : REAL := 0.0;        (* Stand F6 CVC Work Roll Axial Shifting Setpoint Command [mm] (-200 to +200 mm) *)
    fF6_CmdRollCoolingValvePct : REAL := 65.0;       (* Stand F6 Work Roll Cooling Header Modulating Valve [%] (0 to 100 %) *)
    fF6_CalculatedExitThick_h  : REAL := 2.500;      (* Stand F6 BISRA Gauge Meter Estimated Exit Thickness [mm] (1.0 to 35.0 mm) *)
    fF6_TotalRollForce_kN      : REAL := 29120.0;    (* Stand F6 Summed Actual Total Roll Separating Force [kN] (0 to 50000 kN) *)
    fF6_RollGapEccentricityComp: REAL := 0.0;        (* Stand F6 Backup Roll Eccentricity Real-Time Gap Offset [um] (-150 to +150 um) *)

    fF7_CmdServoValve_DS       : REAL := 0.0;        (* Stand F7 Drive-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF7_CmdServoValve_OS       : REAL := 0.0;        (* Stand F7 Operator-Side HAGC High-Response Servo Valve Flow [mA] (-40 to +40 mA) *)
    fF7_CmdRollGapPosition_DS  : REAL := 12.450;     (* Stand F7 DS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF7_CmdRollGapPosition_OS  : REAL := 12.485;     (* Stand F7 OS Hydraulic Cylinder Target Position Command [mm] (0 to 60 mm) *)
    fF7_CmdMainMotorSpeedTrim  : REAL := 0.0;        (* Stand F7 Main Drive Speed Correction Trim Command [rpm] (-50 to +50 rpm) *)
    fF7_CmdWorkRollBending_DS  : REAL := 120.0;      (* Stand F7 Work Roll Bending Cylinder DS Setpoint [bar] (0 to 280 bar) *)
    fF7_CmdWorkRollBending_OS  : REAL := 120.0;      (* Stand F7 Work Roll Bending Cylinder OS Setpoint [bar] (0 to 280 bar) *)
    fF7_CmdWorkRollShiftPos    : REAL := 0.0;        (* Stand F7 CVC Work Roll Axial Shifting Setpoint Command [mm] (-200 to +200 mm) *)
    fF7_CmdRollCoolingValvePct : REAL := 65.0;       (* Stand F7 Work Roll Cooling Header Modulating Valve [%] (0 to 100 %) *)
    fF7_CalculatedExitThick_h  : REAL := 2.500;      (* Stand F7 BISRA Gauge Meter Estimated Exit Thickness [mm] (1.0 to 35.0 mm) *)
    fF7_TotalRollForce_kN      : REAL := 29120.0;    (* Stand F7 Summed Actual Total Roll Separating Force [kN] (0 to 50000 kN) *)
    fF7_RollGapEccentricityComp: REAL := 0.0;        (* Stand F7 Backup Roll Eccentricity Real-Time Gap Offset [um] (-150 to +150 um) *)

    (* --- LOOPER L1 HYDRAULIC & SPEED TRIM ACTUATOR OUTPUTS --- *)
    fL1_CmdHydServoValve       : REAL := 0.0;        (* Looper L1 Fast Proportional Hydraulic Servo Valve Output [mA] (-40 to +40 mA) *)
    fL1_CmdDownstreamSpeedTrim : REAL := 0.0;        (* Looper L1 Feedforward Mass-Flow Speed Correction to Stand F2 [rpm] (-30 to +30 rpm) *)
    fL1_EstimatedSpecificTension:REAL := 14.5;       (* Looper L1 Real-Time Calculated Specific Strip Tension [MPa] (0 to 60 MPa) *)
    fL1_EstimatedStripStorageLen:REAL := 0.125;      (* Looper L1 Strip Loop Storage Deviation Length [m] (-0.25 to +0.25 m) *)

    (* --- LOOPER L2 HYDRAULIC & SPEED TRIM ACTUATOR OUTPUTS --- *)
    fL2_CmdHydServoValve       : REAL := 0.0;        (* Looper L2 Fast Proportional Hydraulic Servo Valve Output [mA] (-40 to +40 mA) *)
    fL2_CmdDownstreamSpeedTrim : REAL := 0.0;        (* Looper L2 Feedforward Mass-Flow Speed Correction to Stand F3 [rpm] (-30 to +30 rpm) *)
    fL2_EstimatedSpecificTension:REAL := 14.5;       (* Looper L2 Real-Time Calculated Specific Strip Tension [MPa] (0 to 60 MPa) *)
    fL2_EstimatedStripStorageLen:REAL := 0.125;      (* Looper L2 Strip Loop Storage Deviation Length [m] (-0.25 to +0.25 m) *)

    (* --- LOOPER L3 HYDRAULIC & SPEED TRIM ACTUATOR OUTPUTS --- *)
    fL3_CmdHydServoValve       : REAL := 0.0;        (* Looper L3 Fast Proportional Hydraulic Servo Valve Output [mA] (-40 to +40 mA) *)
    fL3_CmdDownstreamSpeedTrim : REAL := 0.0;        (* Looper L3 Feedforward Mass-Flow Speed Correction to Stand F4 [rpm] (-30 to +30 rpm) *)
    fL3_EstimatedSpecificTension:REAL := 14.5;       (* Looper L3 Real-Time Calculated Specific Strip Tension [MPa] (0 to 60 MPa) *)
    fL3_EstimatedStripStorageLen:REAL := 0.125;      (* Looper L3 Strip Loop Storage Deviation Length [m] (-0.25 to +0.25 m) *)

    (* --- LOOPER L4 HYDRAULIC & SPEED TRIM ACTUATOR OUTPUTS --- *)
    fL4_CmdHydServoValve       : REAL := 0.0;        (* Looper L4 Fast Proportional Hydraulic Servo Valve Output [mA] (-40 to +40 mA) *)
    fL4_CmdDownstreamSpeedTrim : REAL := 0.0;        (* Looper L4 Feedforward Mass-Flow Speed Correction to Stand F5 [rpm] (-30 to +30 rpm) *)
    fL4_EstimatedSpecificTension:REAL := 14.5;       (* Looper L4 Real-Time Calculated Specific Strip Tension [MPa] (0 to 60 MPa) *)
    fL4_EstimatedStripStorageLen:REAL := 0.125;      (* Looper L4 Strip Loop Storage Deviation Length [m] (-0.25 to +0.25 m) *)

    (* --- LOOPER L5 HYDRAULIC & SPEED TRIM ACTUATOR OUTPUTS --- *)
    fL5_CmdHydServoValve       : REAL := 0.0;        (* Looper L5 Fast Proportional Hydraulic Servo Valve Output [mA] (-40 to +40 mA) *)
    fL5_CmdDownstreamSpeedTrim : REAL := 0.0;        (* Looper L5 Feedforward Mass-Flow Speed Correction to Stand F6 [rpm] (-30 to +30 rpm) *)
    fL5_EstimatedSpecificTension:REAL := 14.5;       (* Looper L5 Real-Time Calculated Specific Strip Tension [MPa] (0 to 60 MPa) *)
    fL5_EstimatedStripStorageLen:REAL := 0.125;      (* Looper L5 Strip Loop Storage Deviation Length [m] (-0.25 to +0.25 m) *)

    (* --- LOOPER L6 HYDRAULIC & SPEED TRIM ACTUATOR OUTPUTS --- *)
    fL6_CmdHydServoValve       : REAL := 0.0;        (* Looper L6 Fast Proportional Hydraulic Servo Valve Output [mA] (-40 to +40 mA) *)
    fL6_CmdDownstreamSpeedTrim : REAL := 0.0;        (* Looper L6 Feedforward Mass-Flow Speed Correction to Stand F7 [rpm] (-30 to +30 rpm) *)
    fL6_EstimatedSpecificTension:REAL := 14.5;       (* Looper L6 Real-Time Calculated Specific Strip Tension [MPa] (0 to 60 MPa) *)
    fL6_EstimatedStripStorageLen:REAL := 0.125;      (* Looper L6 Strip Loop Storage Deviation Length [m] (-0.25 to +0.25 m) *)

    (* --- PROCESS OBSERVERS, THICKNESS, PROFILE & SPC OUTPUTS --- *)
    fExitStripThicknessVoted    : REAL := 2.500;      (* TMR 2oo3 High-Reliability Exit Strip Thickness [mm] (Range: 1.0 to 30.0 mm) *)
    fExitStripThicknessError_um : REAL := 0.0;        (* Exit Strip Thickness Deviation from Reference [um] (-250.0 to +250.0 um) *)
    fExitFinishingTempVoted_degC: REAL := 890.0;      (* TMR 2oo3 High-Reliability F7 Delivery Temperature FDT [deg C] (600 to 1200 deg C) *)
    fExitStripProfileCrownC2_um : REAL := 45.0;       (* Strip Crown Parabolic C2 Coefficient [um] (-50.0 to +150.0 um) *)
    fExitStripProfileCrownC4_um : REAL := 5.2;        (* Strip Edge-Drop Fourth-Order C4 Coefficient [um] (-30.0 to +50.0 um) *)
    fExitStripResidualFlatness_I: REAL := 0.0;        (* Estimated Strip Residual Flatness Buckling Metric [I-unit] (-50 to +50) *)
    fExitMassFlowRate_m3s       : REAL := 0.03906;    (* Mill Delivery Volumetric Mass Flow Rate [m3/s] (0.01 to 0.15 m3/s) *)
    fMassFlowBalanceDiscrepancy : REAL := 0.0;        (* Inter-Stand Mass Flow Continuity Residual Error [m3/s] (-0.01 to +0.01) *)
    fDescalingHeaderControlCmd  : REAL := 100.0;      (* High-Pressure Descaler Header Main Proportional Valve [%] (0 to 100 %) *)
    fInterstandCoolingDuty_F1F2 : REAL := 50.0;       (* Inter-Stand F1-F2 Strip Cooling Header Modulating Duty [%] (0 to 100 %) *)
    fInterstandCoolingDuty_F2F3 : REAL := 50.0;       (* Inter-Stand F2-F3 Strip Cooling Header Modulating Duty [%] (0 to 100 %) *)
    fInterstandCoolingDuty_F3F4 : REAL := 45.0;       (* Inter-Stand F3-F4 Strip Cooling Header Modulating Duty [%] (0 to 100 %) *)
    fInterstandCoolingDuty_F4F5 : REAL := 40.0;       (* Inter-Stand F4-F5 Strip Cooling Header Modulating Duty [%] (0 to 100 %) *)
    fInterstandCoolingDuty_F5F6 : REAL := 35.0;       (* Inter-Stand F5-F6 Strip Cooling Header Modulating Duty [%] (0 to 100 %) *)
    fInterstandCoolingDuty_F6F7 : REAL := 30.0;       (* Inter-Stand F6-F7 Strip Cooling Header Modulating Duty [%] (0 to 100 %) *)

    (* --- PACKML STATE, ISA-18.2 ALARMS & BIT-PACKED TELEMETRY --- *)
    nPackML_CurrentState        : DINT := 1;          (* Active PackML Machine State Enumeration (1=Stopped, 3=Idle, 6=Execute) *)
    sPackML_CurrentStateName    : STRING[32] := 'STOPPED'; (* Active PackML Machine State Human-Readable Designation *)
    bPackML_InExecute           : BOOL := FALSE;      (* System in Active Rolling EXECUTE State Flag [binary] *)
    bPackML_InHolding           : BOOL := FALSE;      (* System in Mill Strip Pause / Holding State Flag [binary] *)
    bPackML_InSuspended         : BOOL := FALSE;      (* System in Upstream/Downstream Starved Suspended State [binary] *)
    bPackML_InAborted           : BOOL := FALSE;      (* System in Emergency Aborted Safe Lockdown State [binary] *)
    dwISA182_AlarmSummary_Word1 : DWORD := 16#00000000;(* Stand 1-4 High/Low Force & Gap Alarm Register [dword] *)
    dwISA182_AlarmSummary_Word2 : DWORD := 16#00000000;(* Stand 5-7 & Looper 1-6 Tension Alarm Register [dword] *)
    dwISA182_AlarmSummary_Word3 : DWORD := 16#00000000;(* Thermal, Descaling & Thickness Alarm Register [dword] *)
    dwISA182_AlarmSummary_Word4 : DWORD := 16#00000000;(* Sensor TMR Discrepancy & Hardware Health Register [dword] *)
    bAnyCriticalAlarmActive     : BOOL := FALSE;      (* High-Priority Critical Trip Alarm Active Summary [binary] *)
    nTotalActiveAlarmsCount     : INT := 0;           (* Total Number of Currently Active Process Alarms [count] *)
    fSPC_RunningMeanThickness_mm: REAL := 2.500;      (* Statistical Process Control Moving 50-Coil Mean Thickness [mm] *)
    fSPC_RunningStdDev_um       : REAL := 4.2;        (* Statistical Process Control Moving Standard Deviation [um] *)
    fSPC_ProcessCapability_Cp   : REAL := 1.85;       (* Mill Process Potential Capability Index Cp (Target > 1.67) *)
    fSPC_ProcessCapability_Cpk  : REAL := 1.78;       (* Mill Realized Performance Capability Index Cpk (Target > 1.33) *)
    dwMillTelemetryStatus_Word1 : DWORD := 16#00000000;(* Mill Automation Master Status Word 1 [dword] *)
    dwMillTelemetryStatus_Word2 : DWORD := 16#00000000;(* Mill Automation Master Status Word 2 [dword] *)
    dwMillTelemetryStatus_Word3 : DWORD := 16#00000000;(* Mill Automation Master Status Word 3 [dword] *)
    dwMillTelemetryStatus_Word4 : DWORD := 16#00000000;(* Mill Automation Master Status Word 4 [dword] *)
END_VAR
VAR
    (* ================================================================================================= *)
    (* SECTION 1: FIRST-PRINCIPLES DISCRETE-TIME STATE-SPACE MATRICES (14x14 DIMENSION)                  *)
    (* States x[1..14]: [h1, h2, h3, h4, h5, h6, h7, sig12, sig23, sig34, sig45, sig56, sig67, T_exit]  *)
    (* Inputs u[1..14]: [S1, S2, S3, S4, S5, S6, S7, v1, v2, v3, v4, v5, v6, v7]                          *)
    (* ================================================================================================= *)
    x_state                 : ARRAY[1..14] OF REAL := [14(0.0)]; (* Current Estimated State Vector x[k] *)
    x_state_next            : ARRAY[1..14] OF REAL := [14(0.0)]; (* Propagated State Vector x[k+1] = A*x + B*u *)
    x_state_hat             : ARRAY[1..14] OF REAL := [14(0.0)]; (* Observer Corrected State Vector x_hat[k] *)
    x_state_pred            : ARRAY[1..14] OF REAL := [14(0.0)]; (* A-priori State Prediction Vector *)
    u_control               : ARRAY[1..14] OF REAL := [14(0.0)]; (* Actual Control Input Vector u[k] *)
    u_control_prev          : ARRAY[1..14] OF REAL := [14(0.0)]; (* Prior Cycle Control Vector u[k-1] for Slew Rate Limiting *)
    y_output_est            : ARRAY[1..14] OF REAL := [14(0.0)]; (* Estimated Output Vector y[k] = C*x + D*u *)
    y_output_meas           : ARRAY[1..14] OF REAL := [14(0.0)]; (* Sensor Measured Output Vector y_meas[k] *)
    y_residual_error        : ARRAY[1..14] OF REAL := [14(0.0)]; (* Observer Innovation Residual Error e[k] = y_meas - y_est *)

    (* Discrete State Transition Matrix A[14x14] — Hot Rolling Mass Flow & Strip Elastic Coupling *)
    matA_Row1               : ARRAY[1..14] OF REAL := [0.9570, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matA_Row2               : ARRAY[1..14] OF REAL := [0.0210, 0.9490, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matA_Row3               : ARRAY[1..14] OF REAL := [0.0000, 0.0210, 0.9410, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000];
    matA_Row4               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0210, 0.9330, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000];
    matA_Row5               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0210, 0.9250, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0000, 0.0000];
    matA_Row6               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0210, 0.9170, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0000];
    matA_Row7               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0210, 0.9090, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150];
    matA_Row8               : ARRAY[1..14] OF REAL := [-0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0210, 0.9010, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matA_Row9               : ARRAY[1..14] OF REAL := [0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0210, 0.8930, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000];
    matA_Row10              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0210, 0.8850, 0.0210, 0.0000, 0.0000, 0.0000];
    matA_Row11              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0210, 0.8770, 0.0210, 0.0000, 0.0000];
    matA_Row12              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0210, 0.8690, 0.0210, 0.0000];
    matA_Row13              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0210, 0.8610, 0.0210];
    matA_Row14              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0210, 0.8530];

    (* Control Input Coupling Matrix B[14x14] — Hydraulic Gap Cylinder & Motor Speed Trim Gains *)
    matB_Row1               : ARRAY[1..14] OF REAL := [0.8429, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0179, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matB_Row2               : ARRAY[1..14] OF REAL := [0.0000, 0.8045, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0357, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matB_Row3               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.7696, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0536, 0.0000, 0.0000, 0.0000, 0.0000];
    matB_Row4               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.7375, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0714, 0.0000, 0.0000, 0.0000];
    matB_Row5               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.7080, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0893, 0.0000, 0.0000];
    matB_Row6               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.6808, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.1071, 0.0000];
    matB_Row7               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.6556, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.1250];
    matB_Row8               : ARRAY[1..14] OF REAL := [0.0350, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.6321, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matB_Row9               : ARRAY[1..14] OF REAL := [0.0000, 0.0700, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.6103, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matB_Row10              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.1050, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.5900, 0.0000, 0.0000, 0.0000, 0.0000];
    matB_Row11              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.1400, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.5710, 0.0000, 0.0000, 0.0000];
    matB_Row12              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.1750, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.5531, 0.0000, 0.0000];
    matB_Row13              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.2100, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.5364, 0.0000];
    matB_Row14              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.2450, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.5206];

    (* Output Measurement Matrix C[14x14] — Thickness, Tension & Pyrometer Sensor Direct Mapping *)
    matC_Row1               : ARRAY[1..14] OF REAL := [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row2               : ARRAY[1..14] OF REAL := [0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row3               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row4               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row5               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row6               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row7               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row8               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row9               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row10              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matC_Row11              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000];
    matC_Row12              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000];
    matC_Row13              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000];
    matC_Row14              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000];

    (* Direct Feedthrough Matrix D[14x14] — High-Frequency Servo Pressure Impact on Gap Deformation *)
    matD_Row1               : ARRAY[1..14] OF REAL := [0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row2               : ARRAY[1..14] OF REAL := [0.0000, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row3               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row4               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row5               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row6               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row7               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row8               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row9               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row10              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row11              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row12              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row13              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matD_Row14              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];

    (* Luenberger / Kalman Observer Optimal Steady-State Gain Matrix L[14x14] *)
    matL_Row1               : ARRAY[1..14] OF REAL := [0.1900, 0.0250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matL_Row2               : ARRAY[1..14] OF REAL := [0.0250, 0.1950, 0.0250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matL_Row3               : ARRAY[1..14] OF REAL := [0.0000, 0.0250, 0.2000, 0.0250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matL_Row4               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0250, 0.2050, 0.0250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matL_Row5               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0250, 0.2100, 0.0250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matL_Row6               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2150, 0.0250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matL_Row7               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2200, 0.0250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matL_Row8               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2250, 0.0250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000];
    matL_Row9               : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2300, 0.0250, 0.0000, 0.0000, 0.0000, 0.0000];
    matL_Row10              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2350, 0.0250, 0.0000, 0.0000, 0.0000];
    matL_Row11              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2400, 0.0250, 0.0000, 0.0000];
    matL_Row12              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2450, 0.0250, 0.0000];
    matL_Row13              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2500, 0.0250];
    matL_Row14              : ARRAY[1..14] OF REAL := [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2550];

    (* ================================================================================================= *)
    (* SECTION 2: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION VARIABLES                 *)
    (* Horizon N = 8 Steps, Quadratic Tracking Q, Actuator Slew R, Terminal P, Unrolled PGD Iterations   *)
    (* ================================================================================================= *)
    diag_Q_StateWeight          : ARRAY[1..14] OF REAL := [120.0, 110.0, 100.0, 95.0, 90.0, 150.0, 350.0, 45.0, 50.0, 55.0, 60.0, 65.0, 75.0, 85.0]; (* State Penalty Q *)
    diag_R_ActuatorSlewWeight   : ARRAY[1..14] OF REAL := [8.5, 8.5, 9.0, 9.0, 9.5, 10.0, 12.0, 4.0, 4.0, 4.5, 4.5, 5.0, 5.5, 6.0]; (* Actuator Penalty R *)
    diag_P_TerminalWeight       : ARRAY[1..14] OF REAL := [250.0, 240.0, 220.0, 210.0, 200.0, 320.0, 850.0, 90.0, 100.0, 110.0, 125.0, 135.0, 150.0, 180.0]; (* Terminal Cost P *)
    u_lower_box_limit           : ARRAY[1..14] OF REAL := [14(-25.0)]; (* Actuator Maximum Negative Limits [mm/s or rpm/s] *)
    u_upper_box_limit           : ARRAY[1..14] OF REAL := [14(25.0)];  (* Actuator Maximum Positive Limits [mm/s or rpm/s] *)
    delta_u_slew_max            : ARRAY[1..14] OF REAL := [14(5.0)];   (* Actuator Rate-of-Change Hard Slew Limit per 2ms Scan *)
    grad_J_cost                 : ARRAY[1..14] OF REAL := [14(0.0)];  (* Gradient Vector of Quadratic Objective Function *)
    u_mpc_candidate             : ARRAY[1..14] OF REAL := [14(0.0)];  (* Projected Candidate Vector for Iterative Solver *)
    fMPC_StepSize_alpha         : REAL := 0.0125;                     (* Projected Gradient Descent Armijo-Tuned Step Size *)
    fMPC_CurrentCost            : REAL := 0.0;                        (* Computed Instantaneous Quadratic Objective Value *)
    fMPC_BestCost               : REAL := 1.0E9;                      (* Best Tracked Optimization Cost within Scan Horizon *)
    nMPC_IterationsExecuted     : INT := 0;                           (* Actual Unrolled PGD Iterations Completed per Scan *)

    (* ================================================================================================= *)
    (* SECTION 3: BISRA GAUGE METER & MILL STAND STRUCTURE PARAMETERS (F1 TO F7)                        *)
    (* Modulus M [kN/mm], Roll Diameters [mm], Friction Coefficients, Roll Eccentricity Filters         *)
    (* ================================================================================================= *)
    (* Stand F1 Structural Mechanical & Roll Parameters *)
    fF1_MillModulus_M           : REAL := 5150.0; (* Stand F1 Mill Housing Spring Modulus M [kN/mm] *)
    fF1_DatumZeroGap_S0         : REAL := 13.800;   (* Stand F1 Calibration Datum Roll Gap Opening S0 [mm] *)
    fF1_WorkRollRadiusNominal   : REAL := 375.0;      (* Stand F1 Nominal Work Roll Barrel Radius R0 [mm] *)
    fF1_BackupRollRadiusNominal : REAL := 800.0;      (* Stand F1 Nominal Backup Roll Barrel Radius [mm] *)
    fF1_HitchcockConstant       : REAL := 0.0000215;  (* Stand F1 Hitchcock Flattening Elastic Constant c [mm2/kN] *)
    fF1_FrictionCoeffNominal    : REAL := 0.265; (* Stand F1 Hot Rolling Friction Coefficient mu *)
    fF1_ForwardSlipCoeff        : REAL := 0.0400;(* Stand F1 Strip Kinematic Forward Slip Factor f *)
    fF1_EccentricityFilter_x1   : REAL := 0.0;        (* Stand F1 Roll Eccentricity State Variable x1 [um] *)
    fF1_EccentricityFilter_x2   : REAL := 0.0;        (* Stand F1 Roll Eccentricity State Variable x2 [um] *)
    fF1_RollEccentricityMag     : REAL := 0.0;        (* Stand F1 Extracted Fundamental Backup Roll Eccentricity [um] *)
    fF1_RollEccentricityPhase   : REAL := 0.0;        (* Stand F1 Backup Roll Rotational Phase Angle [rad] *)

    (* Stand F2 Structural Mechanical & Roll Parameters *)
    fF2_MillModulus_M           : REAL := 5500.0; (* Stand F2 Mill Housing Spring Modulus M [kN/mm] *)
    fF2_DatumZeroGap_S0         : REAL := 12.600;   (* Stand F2 Calibration Datum Roll Gap Opening S0 [mm] *)
    fF2_WorkRollRadiusNominal   : REAL := 375.0;      (* Stand F2 Nominal Work Roll Barrel Radius R0 [mm] *)
    fF2_BackupRollRadiusNominal : REAL := 800.0;      (* Stand F2 Nominal Backup Roll Barrel Radius [mm] *)
    fF2_HitchcockConstant       : REAL := 0.0000215;  (* Stand F2 Hitchcock Flattening Elastic Constant c [mm2/kN] *)
    fF2_FrictionCoeffNominal    : REAL := 0.250; (* Stand F2 Hot Rolling Friction Coefficient mu *)
    fF2_ForwardSlipCoeff        : REAL := 0.0450;(* Stand F2 Strip Kinematic Forward Slip Factor f *)
    fF2_EccentricityFilter_x1   : REAL := 0.0;        (* Stand F2 Roll Eccentricity State Variable x1 [um] *)
    fF2_EccentricityFilter_x2   : REAL := 0.0;        (* Stand F2 Roll Eccentricity State Variable x2 [um] *)
    fF2_RollEccentricityMag     : REAL := 0.0;        (* Stand F2 Extracted Fundamental Backup Roll Eccentricity [um] *)
    fF2_RollEccentricityPhase   : REAL := 0.0;        (* Stand F2 Backup Roll Rotational Phase Angle [rad] *)

    (* Stand F3 Structural Mechanical & Roll Parameters *)
    fF3_MillModulus_M           : REAL := 5850.0; (* Stand F3 Mill Housing Spring Modulus M [kN/mm] *)
    fF3_DatumZeroGap_S0         : REAL := 11.400;   (* Stand F3 Calibration Datum Roll Gap Opening S0 [mm] *)
    fF3_WorkRollRadiusNominal   : REAL := 375.0;      (* Stand F3 Nominal Work Roll Barrel Radius R0 [mm] *)
    fF3_BackupRollRadiusNominal : REAL := 800.0;      (* Stand F3 Nominal Backup Roll Barrel Radius [mm] *)
    fF3_HitchcockConstant       : REAL := 0.0000215;  (* Stand F3 Hitchcock Flattening Elastic Constant c [mm2/kN] *)
    fF3_FrictionCoeffNominal    : REAL := 0.235; (* Stand F3 Hot Rolling Friction Coefficient mu *)
    fF3_ForwardSlipCoeff        : REAL := 0.0500;(* Stand F3 Strip Kinematic Forward Slip Factor f *)
    fF3_EccentricityFilter_x1   : REAL := 0.0;        (* Stand F3 Roll Eccentricity State Variable x1 [um] *)
    fF3_EccentricityFilter_x2   : REAL := 0.0;        (* Stand F3 Roll Eccentricity State Variable x2 [um] *)
    fF3_RollEccentricityMag     : REAL := 0.0;        (* Stand F3 Extracted Fundamental Backup Roll Eccentricity [um] *)
    fF3_RollEccentricityPhase   : REAL := 0.0;        (* Stand F3 Backup Roll Rotational Phase Angle [rad] *)

    (* Stand F4 Structural Mechanical & Roll Parameters *)
    fF4_MillModulus_M           : REAL := 6200.0; (* Stand F4 Mill Housing Spring Modulus M [kN/mm] *)
    fF4_DatumZeroGap_S0         : REAL := 10.200;   (* Stand F4 Calibration Datum Roll Gap Opening S0 [mm] *)
    fF4_WorkRollRadiusNominal   : REAL := 375.0;      (* Stand F4 Nominal Work Roll Barrel Radius R0 [mm] *)
    fF4_BackupRollRadiusNominal : REAL := 800.0;      (* Stand F4 Nominal Backup Roll Barrel Radius [mm] *)
    fF4_HitchcockConstant       : REAL := 0.0000215;  (* Stand F4 Hitchcock Flattening Elastic Constant c [mm2/kN] *)
    fF4_FrictionCoeffNominal    : REAL := 0.220; (* Stand F4 Hot Rolling Friction Coefficient mu *)
    fF4_ForwardSlipCoeff        : REAL := 0.0550;(* Stand F4 Strip Kinematic Forward Slip Factor f *)
    fF4_EccentricityFilter_x1   : REAL := 0.0;        (* Stand F4 Roll Eccentricity State Variable x1 [um] *)
    fF4_EccentricityFilter_x2   : REAL := 0.0;        (* Stand F4 Roll Eccentricity State Variable x2 [um] *)
    fF4_RollEccentricityMag     : REAL := 0.0;        (* Stand F4 Extracted Fundamental Backup Roll Eccentricity [um] *)
    fF4_RollEccentricityPhase   : REAL := 0.0;        (* Stand F4 Backup Roll Rotational Phase Angle [rad] *)

    (* Stand F5 Structural Mechanical & Roll Parameters *)
    fF5_MillModulus_M           : REAL := 6550.0; (* Stand F5 Mill Housing Spring Modulus M [kN/mm] *)
    fF5_DatumZeroGap_S0         : REAL := 9.000;   (* Stand F5 Calibration Datum Roll Gap Opening S0 [mm] *)
    fF5_WorkRollRadiusNominal   : REAL := 375.0;      (* Stand F5 Nominal Work Roll Barrel Radius R0 [mm] *)
    fF5_BackupRollRadiusNominal : REAL := 800.0;      (* Stand F5 Nominal Backup Roll Barrel Radius [mm] *)
    fF5_HitchcockConstant       : REAL := 0.0000215;  (* Stand F5 Hitchcock Flattening Elastic Constant c [mm2/kN] *)
    fF5_FrictionCoeffNominal    : REAL := 0.205; (* Stand F5 Hot Rolling Friction Coefficient mu *)
    fF5_ForwardSlipCoeff        : REAL := 0.0600;(* Stand F5 Strip Kinematic Forward Slip Factor f *)
    fF5_EccentricityFilter_x1   : REAL := 0.0;        (* Stand F5 Roll Eccentricity State Variable x1 [um] *)
    fF5_EccentricityFilter_x2   : REAL := 0.0;        (* Stand F5 Roll Eccentricity State Variable x2 [um] *)
    fF5_RollEccentricityMag     : REAL := 0.0;        (* Stand F5 Extracted Fundamental Backup Roll Eccentricity [um] *)
    fF5_RollEccentricityPhase   : REAL := 0.0;        (* Stand F5 Backup Roll Rotational Phase Angle [rad] *)

    (* Stand F6 Structural Mechanical & Roll Parameters *)
    fF6_MillModulus_M           : REAL := 6900.0; (* Stand F6 Mill Housing Spring Modulus M [kN/mm] *)
    fF6_DatumZeroGap_S0         : REAL := 7.800;   (* Stand F6 Calibration Datum Roll Gap Opening S0 [mm] *)
    fF6_WorkRollRadiusNominal   : REAL := 375.0;      (* Stand F6 Nominal Work Roll Barrel Radius R0 [mm] *)
    fF6_BackupRollRadiusNominal : REAL := 800.0;      (* Stand F6 Nominal Backup Roll Barrel Radius [mm] *)
    fF6_HitchcockConstant       : REAL := 0.0000215;  (* Stand F6 Hitchcock Flattening Elastic Constant c [mm2/kN] *)
    fF6_FrictionCoeffNominal    : REAL := 0.190; (* Stand F6 Hot Rolling Friction Coefficient mu *)
    fF6_ForwardSlipCoeff        : REAL := 0.0650;(* Stand F6 Strip Kinematic Forward Slip Factor f *)
    fF6_EccentricityFilter_x1   : REAL := 0.0;        (* Stand F6 Roll Eccentricity State Variable x1 [um] *)
    fF6_EccentricityFilter_x2   : REAL := 0.0;        (* Stand F6 Roll Eccentricity State Variable x2 [um] *)
    fF6_RollEccentricityMag     : REAL := 0.0;        (* Stand F6 Extracted Fundamental Backup Roll Eccentricity [um] *)
    fF6_RollEccentricityPhase   : REAL := 0.0;        (* Stand F6 Backup Roll Rotational Phase Angle [rad] *)

    (* Stand F7 Structural Mechanical & Roll Parameters *)
    fF7_MillModulus_M           : REAL := 7250.0; (* Stand F7 Mill Housing Spring Modulus M [kN/mm] *)
    fF7_DatumZeroGap_S0         : REAL := 6.600;   (* Stand F7 Calibration Datum Roll Gap Opening S0 [mm] *)
    fF7_WorkRollRadiusNominal   : REAL := 375.0;      (* Stand F7 Nominal Work Roll Barrel Radius R0 [mm] *)
    fF7_BackupRollRadiusNominal : REAL := 800.0;      (* Stand F7 Nominal Backup Roll Barrel Radius [mm] *)
    fF7_HitchcockConstant       : REAL := 0.0000215;  (* Stand F7 Hitchcock Flattening Elastic Constant c [mm2/kN] *)
    fF7_FrictionCoeffNominal    : REAL := 0.175; (* Stand F7 Hot Rolling Friction Coefficient mu *)
    fF7_ForwardSlipCoeff        : REAL := 0.0700;(* Stand F7 Strip Kinematic Forward Slip Factor f *)
    fF7_EccentricityFilter_x1   : REAL := 0.0;        (* Stand F7 Roll Eccentricity State Variable x1 [um] *)
    fF7_EccentricityFilter_x2   : REAL := 0.0;        (* Stand F7 Roll Eccentricity State Variable x2 [um] *)
    fF7_RollEccentricityMag     : REAL := 0.0;        (* Stand F7 Extracted Fundamental Backup Roll Eccentricity [um] *)
    fF7_RollEccentricityPhase   : REAL := 0.0;        (* Stand F7 Backup Roll Rotational Phase Angle [rad] *)

    (* ================================================================================================= *)
    (* SECTION 4: INTER-STAND HYDRAULIC LOOPER DYNAMICS & MULTIVARIABLE OBSERVER (L1 TO L6)              *)
    (* Inertia J [kg*m2], Arm Geometry, Dynamic Strip Tension Observer, Decoupling Gain Matrices         *)
    (* ================================================================================================= *)
    (* Looper L1 Mechanical & Hydraulic Characteristics *)
    fL1_InertiaMoment_J         : REAL := 197.0; (* Looper L1 Arm Assembly Mass Moment of Inertia [kg*m2] *)
    fL1_ArmLength_R             : REAL := 0.650;      (* Looper L1 Pivot-to-Roll Center Distance [m] *)
    fL1_ArmDeadWeight_kg        : REAL := 420.0;      (* Looper L1 Mechanical Arm Tare Mass [kg] *)
    fL1_CylinderBoreDiameter    : REAL := 0.160;      (* Looper L1 Hydraulic Actuator Cylinder Bore [m] *)
    fL1_CylinderRodDiameter     : REAL := 0.090;      (* Looper L1 Hydraulic Actuator Cylinder Rod [m] *)
    fL1_AngleFilter_State       : REAL := 28.0;       (* Looper L1 Damped Angle Observer State [deg] *)
    fL1_TensionFilter_State     : REAL := 65.0;       (* Looper L1 Damped Tension Observer State [kN] *)
    fL1_AngleIntegralError      : REAL := 0.0;        (* Looper L1 Position Loop Anti-Windup Integral Error [deg*s] *)
    fL1_TensionIntegralError    : REAL := 0.0;        (* Looper L1 Tension Loop Anti-Windup Integral Error [kN*s] *)
    fL1_DecouplingFeedforward   : REAL := 0.0;        (* Looper L1 MIMO Cross-Coupling Torque Decoupler [Nm] *)

    (* Looper L2 Mechanical & Hydraulic Characteristics *)
    fL2_InertiaMoment_J         : REAL := 209.0; (* Looper L2 Arm Assembly Mass Moment of Inertia [kg*m2] *)
    fL2_ArmLength_R             : REAL := 0.650;      (* Looper L2 Pivot-to-Roll Center Distance [m] *)
    fL2_ArmDeadWeight_kg        : REAL := 420.0;      (* Looper L2 Mechanical Arm Tare Mass [kg] *)
    fL2_CylinderBoreDiameter    : REAL := 0.160;      (* Looper L2 Hydraulic Actuator Cylinder Bore [m] *)
    fL2_CylinderRodDiameter     : REAL := 0.090;      (* Looper L2 Hydraulic Actuator Cylinder Rod [m] *)
    fL2_AngleFilter_State       : REAL := 28.0;       (* Looper L2 Damped Angle Observer State [deg] *)
    fL2_TensionFilter_State     : REAL := 65.0;       (* Looper L2 Damped Tension Observer State [kN] *)
    fL2_AngleIntegralError      : REAL := 0.0;        (* Looper L2 Position Loop Anti-Windup Integral Error [deg*s] *)
    fL2_TensionIntegralError    : REAL := 0.0;        (* Looper L2 Tension Loop Anti-Windup Integral Error [kN*s] *)
    fL2_DecouplingFeedforward   : REAL := 0.0;        (* Looper L2 MIMO Cross-Coupling Torque Decoupler [Nm] *)

    (* Looper L3 Mechanical & Hydraulic Characteristics *)
    fL3_InertiaMoment_J         : REAL := 221.0; (* Looper L3 Arm Assembly Mass Moment of Inertia [kg*m2] *)
    fL3_ArmLength_R             : REAL := 0.650;      (* Looper L3 Pivot-to-Roll Center Distance [m] *)
    fL3_ArmDeadWeight_kg        : REAL := 420.0;      (* Looper L3 Mechanical Arm Tare Mass [kg] *)
    fL3_CylinderBoreDiameter    : REAL := 0.160;      (* Looper L3 Hydraulic Actuator Cylinder Bore [m] *)
    fL3_CylinderRodDiameter     : REAL := 0.090;      (* Looper L3 Hydraulic Actuator Cylinder Rod [m] *)
    fL3_AngleFilter_State       : REAL := 28.0;       (* Looper L3 Damped Angle Observer State [deg] *)
    fL3_TensionFilter_State     : REAL := 65.0;       (* Looper L3 Damped Tension Observer State [kN] *)
    fL3_AngleIntegralError      : REAL := 0.0;        (* Looper L3 Position Loop Anti-Windup Integral Error [deg*s] *)
    fL3_TensionIntegralError    : REAL := 0.0;        (* Looper L3 Tension Loop Anti-Windup Integral Error [kN*s] *)
    fL3_DecouplingFeedforward   : REAL := 0.0;        (* Looper L3 MIMO Cross-Coupling Torque Decoupler [Nm] *)

    (* Looper L4 Mechanical & Hydraulic Characteristics *)
    fL4_InertiaMoment_J         : REAL := 233.0; (* Looper L4 Arm Assembly Mass Moment of Inertia [kg*m2] *)
    fL4_ArmLength_R             : REAL := 0.650;      (* Looper L4 Pivot-to-Roll Center Distance [m] *)
    fL4_ArmDeadWeight_kg        : REAL := 420.0;      (* Looper L4 Mechanical Arm Tare Mass [kg] *)
    fL4_CylinderBoreDiameter    : REAL := 0.160;      (* Looper L4 Hydraulic Actuator Cylinder Bore [m] *)
    fL4_CylinderRodDiameter     : REAL := 0.090;      (* Looper L4 Hydraulic Actuator Cylinder Rod [m] *)
    fL4_AngleFilter_State       : REAL := 28.0;       (* Looper L4 Damped Angle Observer State [deg] *)
    fL4_TensionFilter_State     : REAL := 65.0;       (* Looper L4 Damped Tension Observer State [kN] *)
    fL4_AngleIntegralError      : REAL := 0.0;        (* Looper L4 Position Loop Anti-Windup Integral Error [deg*s] *)
    fL4_TensionIntegralError    : REAL := 0.0;        (* Looper L4 Tension Loop Anti-Windup Integral Error [kN*s] *)
    fL4_DecouplingFeedforward   : REAL := 0.0;        (* Looper L4 MIMO Cross-Coupling Torque Decoupler [Nm] *)

    (* Looper L5 Mechanical & Hydraulic Characteristics *)
    fL5_InertiaMoment_J         : REAL := 245.0; (* Looper L5 Arm Assembly Mass Moment of Inertia [kg*m2] *)
    fL5_ArmLength_R             : REAL := 0.650;      (* Looper L5 Pivot-to-Roll Center Distance [m] *)
    fL5_ArmDeadWeight_kg        : REAL := 420.0;      (* Looper L5 Mechanical Arm Tare Mass [kg] *)
    fL5_CylinderBoreDiameter    : REAL := 0.160;      (* Looper L5 Hydraulic Actuator Cylinder Bore [m] *)
    fL5_CylinderRodDiameter     : REAL := 0.090;      (* Looper L5 Hydraulic Actuator Cylinder Rod [m] *)
    fL5_AngleFilter_State       : REAL := 28.0;       (* Looper L5 Damped Angle Observer State [deg] *)
    fL5_TensionFilter_State     : REAL := 65.0;       (* Looper L5 Damped Tension Observer State [kN] *)
    fL5_AngleIntegralError      : REAL := 0.0;        (* Looper L5 Position Loop Anti-Windup Integral Error [deg*s] *)
    fL5_TensionIntegralError    : REAL := 0.0;        (* Looper L5 Tension Loop Anti-Windup Integral Error [kN*s] *)
    fL5_DecouplingFeedforward   : REAL := 0.0;        (* Looper L5 MIMO Cross-Coupling Torque Decoupler [Nm] *)

    (* Looper L6 Mechanical & Hydraulic Characteristics *)
    fL6_InertiaMoment_J         : REAL := 257.0; (* Looper L6 Arm Assembly Mass Moment of Inertia [kg*m2] *)
    fL6_ArmLength_R             : REAL := 0.650;      (* Looper L6 Pivot-to-Roll Center Distance [m] *)
    fL6_ArmDeadWeight_kg        : REAL := 420.0;      (* Looper L6 Mechanical Arm Tare Mass [kg] *)
    fL6_CylinderBoreDiameter    : REAL := 0.160;      (* Looper L6 Hydraulic Actuator Cylinder Bore [m] *)
    fL6_CylinderRodDiameter     : REAL := 0.090;      (* Looper L6 Hydraulic Actuator Cylinder Rod [m] *)
    fL6_AngleFilter_State       : REAL := 28.0;       (* Looper L6 Damped Angle Observer State [deg] *)
    fL6_TensionFilter_State     : REAL := 65.0;       (* Looper L6 Damped Tension Observer State [kN] *)
    fL6_AngleIntegralError      : REAL := 0.0;        (* Looper L6 Position Loop Anti-Windup Integral Error [deg*s] *)
    fL6_TensionIntegralError    : REAL := 0.0;        (* Looper L6 Tension Loop Anti-Windup Integral Error [kN*s] *)
    fL6_DecouplingFeedforward   : REAL := 0.0;        (* Looper L6 MIMO Cross-Coupling Torque Decoupler [Nm] *)

    (* ================================================================================================= *)
    (* SECTION 5: 2D WORK ROLL THERMAL CROWN & WEAR MODEL (16 AXIAL SLICES ACROSS 7 STANDS)               *)
    (* Finite Difference Radial-Axial Heat Diffusion, Thermal Expansion & Continuous Roll Wear           *)
    (* ================================================================================================= *)
    fThermalExpansionCoeffRoll  : REAL := 0.0000125;                  (* High-Cr Iron Roll Linear Thermal Expansion [1/deg C] *)
    fThermalDiffusivityRoll     : REAL := 0.0000095;                  (* Work Roll Shell Material Thermal Diffusivity [m2/s] *)
    fRollCoreConductivity       : REAL := 32.5;                       (* Heat Transfer Coefficient to Roll Internal Core [W/m2*K] *)
    fRollCoolingConvectionCoeff : REAL := 4500.0;                     (* Header Spray Forced Convection Heat Transfer [W/m2*K] *)
    fRollWearCoefficient        : REAL := 0.000000045;                (* Archard Adhesive-Abrasive Roll Wear Rate [mm/kN*m] *)
    fReferenceAmbientTemp       : REAL := 30.0;                       (* Base Ambient Reference Temperature [deg C] *)

    (* Stand F1 16 Axial Barrel Slices (z = -937.5 mm to +937.5 mm in 125 mm increments) *)
    arrF1_RollTemp_Surface      : ARRAY[1..16] OF REAL := [16(75.0)]; (* Stand F1 Work Roll Barrel Surface Temperatures [deg C] *)
    arrF1_RollTemp_Core         : ARRAY[1..16] OF REAL := [16(65.0)]; (* Stand F1 Work Roll Barrel Core Temperatures [deg C] *)
    arrF1_ThermalCrownProfile_um: ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F1 Local Thermal Expansion Profile [um] *)
    arrF1_RollWearProfile_um    : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F1 Cumulative Roll Wear Depth Profile [um] *)
    arrF1_NetRollProfile_um     : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F1 Net Combined Ground + Thermal - Wear Profile [um] *)
    fF1_CalculatedCrown_C2      : REAL := 0.0;                       (* Stand F1 Legendre Parabolic Crown Coefficient C2 [um] *)
    fF1_CalculatedCrown_C4      : REAL := 0.0;                       (* Stand F1 Legendre Fourth-Order Edge Crown C4 [um] *)

    (* Stand F2 16 Axial Barrel Slices (z = -937.5 mm to +937.5 mm in 125 mm increments) *)
    arrF2_RollTemp_Surface      : ARRAY[1..16] OF REAL := [16(75.0)]; (* Stand F2 Work Roll Barrel Surface Temperatures [deg C] *)
    arrF2_RollTemp_Core         : ARRAY[1..16] OF REAL := [16(65.0)]; (* Stand F2 Work Roll Barrel Core Temperatures [deg C] *)
    arrF2_ThermalCrownProfile_um: ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F2 Local Thermal Expansion Profile [um] *)
    arrF2_RollWearProfile_um    : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F2 Cumulative Roll Wear Depth Profile [um] *)
    arrF2_NetRollProfile_um     : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F2 Net Combined Ground + Thermal - Wear Profile [um] *)
    fF2_CalculatedCrown_C2      : REAL := 0.0;                       (* Stand F2 Legendre Parabolic Crown Coefficient C2 [um] *)
    fF2_CalculatedCrown_C4      : REAL := 0.0;                       (* Stand F2 Legendre Fourth-Order Edge Crown C4 [um] *)

    (* Stand F3 16 Axial Barrel Slices (z = -937.5 mm to +937.5 mm in 125 mm increments) *)
    arrF3_RollTemp_Surface      : ARRAY[1..16] OF REAL := [16(75.0)]; (* Stand F3 Work Roll Barrel Surface Temperatures [deg C] *)
    arrF3_RollTemp_Core         : ARRAY[1..16] OF REAL := [16(65.0)]; (* Stand F3 Work Roll Barrel Core Temperatures [deg C] *)
    arrF3_ThermalCrownProfile_um: ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F3 Local Thermal Expansion Profile [um] *)
    arrF3_RollWearProfile_um    : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F3 Cumulative Roll Wear Depth Profile [um] *)
    arrF3_NetRollProfile_um     : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F3 Net Combined Ground + Thermal - Wear Profile [um] *)
    fF3_CalculatedCrown_C2      : REAL := 0.0;                       (* Stand F3 Legendre Parabolic Crown Coefficient C2 [um] *)
    fF3_CalculatedCrown_C4      : REAL := 0.0;                       (* Stand F3 Legendre Fourth-Order Edge Crown C4 [um] *)

    (* Stand F4 16 Axial Barrel Slices (z = -937.5 mm to +937.5 mm in 125 mm increments) *)
    arrF4_RollTemp_Surface      : ARRAY[1..16] OF REAL := [16(75.0)]; (* Stand F4 Work Roll Barrel Surface Temperatures [deg C] *)
    arrF4_RollTemp_Core         : ARRAY[1..16] OF REAL := [16(65.0)]; (* Stand F4 Work Roll Barrel Core Temperatures [deg C] *)
    arrF4_ThermalCrownProfile_um: ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F4 Local Thermal Expansion Profile [um] *)
    arrF4_RollWearProfile_um    : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F4 Cumulative Roll Wear Depth Profile [um] *)
    arrF4_NetRollProfile_um     : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F4 Net Combined Ground + Thermal - Wear Profile [um] *)
    fF4_CalculatedCrown_C2      : REAL := 0.0;                       (* Stand F4 Legendre Parabolic Crown Coefficient C2 [um] *)
    fF4_CalculatedCrown_C4      : REAL := 0.0;                       (* Stand F4 Legendre Fourth-Order Edge Crown C4 [um] *)

    (* Stand F5 16 Axial Barrel Slices (z = -937.5 mm to +937.5 mm in 125 mm increments) *)
    arrF5_RollTemp_Surface      : ARRAY[1..16] OF REAL := [16(75.0)]; (* Stand F5 Work Roll Barrel Surface Temperatures [deg C] *)
    arrF5_RollTemp_Core         : ARRAY[1..16] OF REAL := [16(65.0)]; (* Stand F5 Work Roll Barrel Core Temperatures [deg C] *)
    arrF5_ThermalCrownProfile_um: ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F5 Local Thermal Expansion Profile [um] *)
    arrF5_RollWearProfile_um    : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F5 Cumulative Roll Wear Depth Profile [um] *)
    arrF5_NetRollProfile_um     : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F5 Net Combined Ground + Thermal - Wear Profile [um] *)
    fF5_CalculatedCrown_C2      : REAL := 0.0;                       (* Stand F5 Legendre Parabolic Crown Coefficient C2 [um] *)
    fF5_CalculatedCrown_C4      : REAL := 0.0;                       (* Stand F5 Legendre Fourth-Order Edge Crown C4 [um] *)

    (* Stand F6 16 Axial Barrel Slices (z = -937.5 mm to +937.5 mm in 125 mm increments) *)
    arrF6_RollTemp_Surface      : ARRAY[1..16] OF REAL := [16(75.0)]; (* Stand F6 Work Roll Barrel Surface Temperatures [deg C] *)
    arrF6_RollTemp_Core         : ARRAY[1..16] OF REAL := [16(65.0)]; (* Stand F6 Work Roll Barrel Core Temperatures [deg C] *)
    arrF6_ThermalCrownProfile_um: ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F6 Local Thermal Expansion Profile [um] *)
    arrF6_RollWearProfile_um    : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F6 Cumulative Roll Wear Depth Profile [um] *)
    arrF6_NetRollProfile_um     : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F6 Net Combined Ground + Thermal - Wear Profile [um] *)
    fF6_CalculatedCrown_C2      : REAL := 0.0;                       (* Stand F6 Legendre Parabolic Crown Coefficient C2 [um] *)
    fF6_CalculatedCrown_C4      : REAL := 0.0;                       (* Stand F6 Legendre Fourth-Order Edge Crown C4 [um] *)

    (* Stand F7 16 Axial Barrel Slices (z = -937.5 mm to +937.5 mm in 125 mm increments) *)
    arrF7_RollTemp_Surface      : ARRAY[1..16] OF REAL := [16(75.0)]; (* Stand F7 Work Roll Barrel Surface Temperatures [deg C] *)
    arrF7_RollTemp_Core         : ARRAY[1..16] OF REAL := [16(65.0)]; (* Stand F7 Work Roll Barrel Core Temperatures [deg C] *)
    arrF7_ThermalCrownProfile_um: ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F7 Local Thermal Expansion Profile [um] *)
    arrF7_RollWearProfile_um    : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F7 Cumulative Roll Wear Depth Profile [um] *)
    arrF7_NetRollProfile_um     : ARRAY[1..16] OF REAL := [16(0.0)];  (* Stand F7 Net Combined Ground + Thermal - Wear Profile [um] *)
    fF7_CalculatedCrown_C2      : REAL := 0.0;                       (* Stand F7 Legendre Parabolic Crown Coefficient C2 [um] *)
    fF7_CalculatedCrown_C4      : REAL := 0.0;                       (* Stand F7 Legendre Fourth-Order Edge Crown C4 [um] *)

    (* ================================================================================================= *)
    (* SECTION 6: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING & FAULT TRACKING RECORDS                  *)
    (* 4 Redundant Sensor Triads: Exit Thickness, Stand 4 Force, Looper 3 Tension, Delivery Pyrometer    *)
    (* ================================================================================================= *)
    (* Exit Strip Thickness Gamma Gauges [mm] *)
    fTMR1_Thickness_VotedValue           : REAL := 0.0;        (* Voted High-Integrity Output Value *)
    fTMR1_Thickness_DiscrepancyLimit     : REAL := 0.080;      (* Maximum Permissible Deviation between Healthy Channels *)
    fTMR1_Thickness_DiscrepTimer_AB      : REAL := 0.0;        (* Channel A vs Channel B Discrepancy Debounce Timer [s] *)
    fTMR1_Thickness_DiscrepTimer_BC      : REAL := 0.0;        (* Channel B vs Channel C Discrepancy Debounce Timer [s] *)
    fTMR1_Thickness_DiscrepTimer_CA      : REAL := 0.0;        (* Channel C vs Channel A Discrepancy Debounce Timer [s] *)
    bTMR1_Thickness_DiscrepAlarm_AB      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel A vs B [binary] *)
    bTMR1_Thickness_DiscrepAlarm_BC      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel B vs C [binary] *)
    bTMR1_Thickness_DiscrepAlarm_CA      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel C vs A [binary] *)
    nTMR1_Thickness_OperatingDegradeMode : INT := 3;           (* Current Redundancy Mode: 3=All 3 Valid, 2=Dual Redundant, 1=Single, 0=FailSafe *)
    bTMR1_Thickness_TriadFaultAlarm      : BOOL := FALSE;      (* Complete Triad Failure Signal [binary] *)

    (* Stand F4 Heavy Roll Force Load Cells [kN] *)
    fTMR2_F4Force_VotedValue           : REAL := 0.0;        (* Voted High-Integrity Output Value *)
    fTMR2_F4Force_DiscrepancyLimit     : REAL := 1500.0;      (* Maximum Permissible Deviation between Healthy Channels *)
    fTMR2_F4Force_DiscrepTimer_AB      : REAL := 0.0;        (* Channel A vs Channel B Discrepancy Debounce Timer [s] *)
    fTMR2_F4Force_DiscrepTimer_BC      : REAL := 0.0;        (* Channel B vs Channel C Discrepancy Debounce Timer [s] *)
    fTMR2_F4Force_DiscrepTimer_CA      : REAL := 0.0;        (* Channel C vs Channel A Discrepancy Debounce Timer [s] *)
    bTMR2_F4Force_DiscrepAlarm_AB      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel A vs B [binary] *)
    bTMR2_F4Force_DiscrepAlarm_BC      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel B vs C [binary] *)
    bTMR2_F4Force_DiscrepAlarm_CA      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel C vs A [binary] *)
    nTMR2_F4Force_OperatingDegradeMode : INT := 3;           (* Current Redundancy Mode: 3=All 3 Valid, 2=Dual Redundant, 1=Single, 0=FailSafe *)
    bTMR2_F4Force_TriadFaultAlarm      : BOOL := FALSE;      (* Complete Triad Failure Signal [binary] *)

    (* Looper L3 Inter-Stand Strip Tension Transducers [kN] *)
    fTMR3_L3Tension_VotedValue           : REAL := 0.0;        (* Voted High-Integrity Output Value *)
    fTMR3_L3Tension_DiscrepancyLimit     : REAL := 12.0;      (* Maximum Permissible Deviation between Healthy Channels *)
    fTMR3_L3Tension_DiscrepTimer_AB      : REAL := 0.0;        (* Channel A vs Channel B Discrepancy Debounce Timer [s] *)
    fTMR3_L3Tension_DiscrepTimer_BC      : REAL := 0.0;        (* Channel B vs Channel C Discrepancy Debounce Timer [s] *)
    fTMR3_L3Tension_DiscrepTimer_CA      : REAL := 0.0;        (* Channel C vs Channel A Discrepancy Debounce Timer [s] *)
    bTMR3_L3Tension_DiscrepAlarm_AB      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel A vs B [binary] *)
    bTMR3_L3Tension_DiscrepAlarm_BC      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel B vs C [binary] *)
    bTMR3_L3Tension_DiscrepAlarm_CA      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel C vs A [binary] *)
    nTMR3_L3Tension_OperatingDegradeMode : INT := 3;           (* Current Redundancy Mode: 3=All 3 Valid, 2=Dual Redundant, 1=Single, 0=FailSafe *)
    bTMR3_L3Tension_TriadFaultAlarm      : BOOL := FALSE;      (* Complete Triad Failure Signal [binary] *)

    (* F7 Exit Finishing Delivery Optical Pyrometers [deg C] *)
    fTMR4_ExitPyrometer_VotedValue           : REAL := 0.0;        (* Voted High-Integrity Output Value *)
    fTMR4_ExitPyrometer_DiscrepancyLimit     : REAL := 25.0;      (* Maximum Permissible Deviation between Healthy Channels *)
    fTMR4_ExitPyrometer_DiscrepTimer_AB      : REAL := 0.0;        (* Channel A vs Channel B Discrepancy Debounce Timer [s] *)
    fTMR4_ExitPyrometer_DiscrepTimer_BC      : REAL := 0.0;        (* Channel B vs Channel C Discrepancy Debounce Timer [s] *)
    fTMR4_ExitPyrometer_DiscrepTimer_CA      : REAL := 0.0;        (* Channel C vs Channel A Discrepancy Debounce Timer [s] *)
    bTMR4_ExitPyrometer_DiscrepAlarm_AB      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel A vs B [binary] *)
    bTMR4_ExitPyrometer_DiscrepAlarm_BC      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel B vs C [binary] *)
    bTMR4_ExitPyrometer_DiscrepAlarm_CA      : BOOL := FALSE;      (* Persistent Discrepancy Alarm Channel C vs A [binary] *)
    nTMR4_ExitPyrometer_OperatingDegradeMode : INT := 3;           (* Current Redundancy Mode: 3=All 3 Valid, 2=Dual Redundant, 1=Single, 0=FailSafe *)
    bTMR4_ExitPyrometer_TriadFaultAlarm      : BOOL := FALSE;      (* Complete Triad Failure Signal [binary] *)

    (* ================================================================================================= *)
    (* SECTION 7: 16-STAGE DETERMINISTIC PACKML FINITE STATE MACHINE (ISA-TR88.00.02)                   *)
    (* Complete State Enums, Transition Conditions, Dwell Timers, Mill Threading Tracking                *)
    (* ================================================================================================= *)
    fPackML_StateDwellTimer     : REAL := 0.0;        (* Active State Dwell Time Accumulator [s] *)
    nPackML_PreviousState       : DINT := 0;          (* Prior PackML State Register for Edge Detection *)
    bPackML_StateEntryEdge      : BOOL := FALSE;      (* Rising Pulse on State Transition Entry [binary] *)
    bPackML_StateExitEdge       : BOOL := FALSE;      (* Falling Pulse on State Transition Exit [binary] *)
    bMillPermissivesSatisfied   : BOOL := FALSE;      (* Comprehensive Mill Start Permissives Interlock Satisfied [binary] *)
    bStripThreadingActive       : BOOL := FALSE;      (* Automated Mill Strip Head-End Threading Sequence Running [binary] *)
    bStripTailoutActive         : BOOL := FALSE;      (* Automated Mill Strip Tail-End Unthreading Sequence Running [binary] *)
    nActiveStandsInBiteCount    : INT := 0;           (* Total Number of Stands F1-F7 Currently Rolling Steel [count] *)
    fThreadingLeadSpeedRatio    : REAL := 1.015;      (* Head-End Impact Feedforward Lead Speed Ratio (1.5% Over-speed) *)
    fTailoutUnloadingRate       : REAL := 12.0;       (* Tail-End Controlled Tension Ramp-Down Speed [kN/s] *)
    arrStandBiteOccupied        : ARRAY[1..7] OF BOOL := [7(FALSE)]; (* Hot Metal in Bite Flag for Each Stand F1-F7 *)

    (* ================================================================================================= *)
    (* SECTION 8: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MONITORING RECORDS                             *)
    (* 16 Industrial Monitored Variables with HH, H, L, LL Limits, Deadbands, Debounce & Priorities     *)
    (* ================================================================================================= *)
    (* Alarm Channel #01 Configuration & Dynamic Tracking Structure *)
    fAlarm01_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #01 *)
    fAlarm01_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm01_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm01_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm01_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm01_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm01_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm01_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm01_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm01_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm01_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm01_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm01_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm01_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm01_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm01_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm01_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm01_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #02 Configuration & Dynamic Tracking Structure *)
    fAlarm02_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #02 *)
    fAlarm02_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm02_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm02_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm02_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm02_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm02_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm02_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm02_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm02_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm02_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm02_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm02_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm02_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm02_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm02_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm02_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm02_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #03 Configuration & Dynamic Tracking Structure *)
    fAlarm03_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #03 *)
    fAlarm03_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm03_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm03_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm03_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm03_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm03_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm03_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm03_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm03_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm03_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm03_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm03_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm03_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm03_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm03_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm03_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm03_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #04 Configuration & Dynamic Tracking Structure *)
    fAlarm04_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #04 *)
    fAlarm04_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm04_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm04_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm04_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm04_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm04_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm04_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm04_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm04_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm04_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm04_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm04_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm04_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm04_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm04_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm04_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm04_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #05 Configuration & Dynamic Tracking Structure *)
    fAlarm05_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #05 *)
    fAlarm05_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm05_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm05_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm05_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm05_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm05_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm05_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm05_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm05_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm05_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm05_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm05_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm05_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm05_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm05_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm05_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm05_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #06 Configuration & Dynamic Tracking Structure *)
    fAlarm06_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #06 *)
    fAlarm06_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm06_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm06_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm06_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm06_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm06_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm06_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm06_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm06_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm06_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm06_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm06_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm06_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm06_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm06_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm06_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm06_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #07 Configuration & Dynamic Tracking Structure *)
    fAlarm07_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #07 *)
    fAlarm07_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm07_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm07_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm07_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm07_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm07_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm07_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm07_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm07_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm07_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm07_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm07_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm07_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm07_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm07_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm07_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm07_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #08 Configuration & Dynamic Tracking Structure *)
    fAlarm08_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #08 *)
    fAlarm08_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm08_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm08_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm08_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm08_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm08_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm08_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm08_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm08_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm08_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm08_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm08_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm08_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm08_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm08_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm08_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm08_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #09 Configuration & Dynamic Tracking Structure *)
    fAlarm09_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #09 *)
    fAlarm09_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm09_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm09_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm09_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm09_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm09_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm09_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm09_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm09_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm09_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm09_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm09_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm09_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm09_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm09_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm09_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm09_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #10 Configuration & Dynamic Tracking Structure *)
    fAlarm10_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #10 *)
    fAlarm10_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm10_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm10_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm10_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm10_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm10_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm10_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm10_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm10_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm10_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm10_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm10_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm10_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm10_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm10_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm10_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm10_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #11 Configuration & Dynamic Tracking Structure *)
    fAlarm11_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #11 *)
    fAlarm11_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm11_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm11_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm11_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm11_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm11_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm11_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm11_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm11_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm11_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm11_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm11_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm11_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm11_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm11_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm11_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm11_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #12 Configuration & Dynamic Tracking Structure *)
    fAlarm12_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #12 *)
    fAlarm12_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm12_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm12_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm12_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm12_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm12_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm12_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm12_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm12_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm12_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm12_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm12_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm12_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm12_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm12_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm12_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm12_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #13 Configuration & Dynamic Tracking Structure *)
    fAlarm13_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #13 *)
    fAlarm13_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm13_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm13_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm13_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm13_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm13_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm13_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm13_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm13_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm13_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm13_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm13_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm13_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm13_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm13_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm13_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm13_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #14 Configuration & Dynamic Tracking Structure *)
    fAlarm14_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #14 *)
    fAlarm14_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm14_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm14_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm14_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm14_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm14_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm14_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm14_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm14_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm14_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm14_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm14_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm14_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm14_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm14_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm14_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm14_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #15 Configuration & Dynamic Tracking Structure *)
    fAlarm15_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #15 *)
    fAlarm15_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm15_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm15_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm15_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm15_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm15_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm15_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm15_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm15_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm15_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm15_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm15_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm15_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm15_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm15_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm15_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm15_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* Alarm Channel #16 Configuration & Dynamic Tracking Structure *)
    fAlarm16_MonitoredValue    : REAL := 0.0;        (* Current Scaled Analog Value for Channel #16 *)
    fAlarm16_TripLimit_HH      : REAL := 100.0;      (* High-High Critical Trip Point Limit *)
    fAlarm16_TripLimit_H       : REAL := 80.0;       (* High Warning Trip Point Limit *)
    fAlarm16_TripLimit_L       : REAL := 20.0;       (* Low Warning Trip Point Limit *)
    fAlarm16_TripLimit_LL      : REAL := 10.0;       (* Low-Low Critical Trip Point Limit *)
    fAlarm16_HysteresisBand    : REAL := 2.5;        (* Hysteresis Deadband to Prevent Nuisance Chatter *)
    fAlarm16_DebounceOnTime    : REAL := 0.250;      (* Alarm Assertion Time-Delay Filter [s] *)
    fAlarm16_DebounceOffTime   : REAL := 0.500;      (* Alarm De-assertion Reset Time-Delay Filter [s] *)
    fAlarm16_Timer_HH          : REAL := 0.0;        (* High-High Condition Persistence Timer [s] *)
    fAlarm16_Timer_H           : REAL := 0.0;        (* High Condition Persistence Timer [s] *)
    fAlarm16_Timer_L           : REAL := 0.0;        (* Low Condition Persistence Timer [s] *)
    fAlarm16_Timer_LL          : REAL := 0.0;        (* Low-Low Condition Persistence Timer [s] *)
    bAlarm16_Active_HH         : BOOL := FALSE;      (* High-High Critical Alarm Active Status [binary] *)
    bAlarm16_Active_H          : BOOL := FALSE;      (* High Warning Alarm Active Status [binary] *)
    bAlarm16_Active_L          : BOOL := FALSE;      (* Low Warning Alarm Active Status [binary] *)
    bAlarm16_Active_LL         : BOOL := FALSE;      (* Low-Low Critical Alarm Active Status [binary] *)
    bAlarm16_Latched_HH        : BOOL := FALSE;      (* High-High Operator Acknowledge Required Latch [binary] *)
    nAlarm16_PriorityLevel     : INT := 3;           (* ISA-18.2 Priority Level: 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* ================================================================================================= *)
    (* SECTION 9: ISO 13849-1 CATEGORY 4 PL e SAFETY DUAL-CHANNEL CROSS-MONITORING                      *)
    (* Discrepancy Fault Timers (<15 ms), Pulse Stretchers, Hardware Health Registers                   *)
    (* ================================================================================================= *)
    fSIF_EstopDiscrepTimer      : REAL := 0.0;        (* Dual-Channel E-Stop Contact Discrepancy Timer [s] *)
    fSIF_GateDiscrepTimer       : REAL := 0.0;        (* Dual-Channel Perimeter Gate Discrepancy Timer [s] *)
    fSIF_AccumDiscrepTimer      : REAL := 0.0;        (* Dual-Channel Hydraulic Accumulator Discrepancy Timer [s] *)
    fSIF_CobbleDiscrepTimer     : REAL := 0.0;        (* Dual-Channel Radar Cobble Sensor Discrepancy Timer [s] *)
    fSIF_JamDiscrepTimer        : REAL := 0.0;        (* Dual-Channel Overload Jam Interlock Discrepancy Timer [s] *)
    fSIF_FastDumpPulseStretcher : REAL := 0.0;        (* Fast Gap Emergency Dump Solenoid Pulse Hold Duration [s] *)
    fSIF_DiscrepancyThreshold   : REAL := 0.015;      (* Maximum Tolerable Dual-Channel Skew (15 ms) [s] *)
    bSIF_EstopDiscrepFault      : BOOL := FALSE;      (* E-Stop Channel Discrepancy Fault Latched [binary] *)
    bSIF_GateDiscrepFault       : BOOL := FALSE;      (* Safety Gate Channel Discrepancy Fault Latched [binary] *)
    bSIF_AccumDiscrepFault      : BOOL := FALSE;      (* Accumulator Channel Discrepancy Fault Latched [binary] *)
    bSIF_CobbleDiscrepFault     : BOOL := FALSE;      (* Cobble Sensor Channel Discrepancy Fault Latched [binary] *)
    bSIF_JamDiscrepFault        : BOOL := FALSE;      (* Jam Interlock Channel Discrepancy Fault Latched [binary] *)
    bSIF_FastDumpLatched        : BOOL := FALSE;      (* Emergency Roll Gap Fast Open Safety Solenoid Latched [binary] *)

    (* ================================================================================================= *)
    (* SECTION 10: ROLLING 50-COIL STATISTICAL PROCESS CONTROL (SPC) & TELEMETRY REGISTERS             *)
    (* Ring Buffer, Moving Mean, Variance, Kurtosis, Skewness, Cp, Cpk, Bit-Packing Working Variables   *)
    (* ================================================================================================= *)
    arrSPC_CoilHistoryBuffer    : ARRAY[1..50] OF REAL := [50(2.500)]; (* 50-Coil Circular Ring Buffer of Mean Exit Thickness [mm] *)
    nSPC_BufferWriteIndex       : INT := 1;                           (* Current Circular Buffer Write Pointer [1..50] *)
    nSPC_CoilsLoggedCount       : INT := 0;                           (* Total Valid Coils Registered in Current Rolling Campaign *)
    fSPC_SumThickness           : REAL := 125.0;                      (* Sum of 50-Coil Thickness Values [mm] *)
    fSPC_SumSquaredThickness    : REAL := 312.5;                      (* Sum of Squared 50-Coil Thickness Values [mm2] *)
    fSPC_UpperSpecLimit_USL     : REAL := 2.550;                      (* Product Technical Specification Upper Limit [mm] *)
    fSPC_LowerSpecLimit_LSL     : REAL := 2.450;                      (* Product Technical Specification Lower Limit [mm] *)
    bCoilCompletionDetected     : BOOL := FALSE;                      (* Trailing Edge Detector for Finished Strip Coil [binary] *)
    bCoilEdgeMemory             : BOOL := FALSE;                      (* Prior Scan Strip Presence Memory Flag [binary] *)
    dwTempBitField              : DWORD := 16#00000000;               (* Temporary Register for High-Speed Bitwise Assembly *)
    iLoopVar1                   : INT := 0;                           (* Reusable Loop Index 1 *)
    iLoopVar2                   : INT := 0;                           (* Reusable Loop Index 2 *)
    iLoopVar3                   : INT := 0;                           (* Reusable Loop Index 3 *)
    fTempRealCalc1              : REAL := 0.0;                        (* Temporary Floating-Point Math Register 1 *)
    fTempRealCalc2              : REAL := 0.0;                        (* Temporary Floating-Point Math Register 2 *)
    fTempRealCalc3              : REAL := 0.0;                        (* Temporary Floating-Point Math Register 3 *)
    fTempRealCalc4              : REAL := 0.0;                        (* Temporary Floating-Point Math Register 4 *)
END_VAR
(* =================================================================================================== *)
(* PHASE 1: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS              *)
(* Dual-Channel Redundant Cross-Monitoring, 15 ms Discrepancy Debounce & Fast Hydraulic Gap Opening    *)
(* =================================================================================================== *)

IF NOT bEnable THEN
    bSIF_EmergencyGapTripActive  := TRUE;
    bSIF_FastDumpSolenoidsActive := TRUE;
    bSIF_MillEmergencyCoastActive:= TRUE;
    bSIF_SafetySystemHealthy     := FALSE;
    dwSIF_FaultDiagnosticCode    := 16#00000001; (* Bit 0: Block Disabled *)
    RETURN;
END_IF;

(* --- CHANNEL A & CHANNEL B DISCREPANCY CROSS-MONITORING --- *)
(* 1. Emergency Stop Dual-Channel Consistency Check *)
IF (bSafetyEmergencyStop_ChA XOR bSafetyEmergencyStop_ChB) THEN
    fSIF_EstopDiscrepTimer := fSIF_EstopDiscrepTimer + fCycleTime_dt;
    IF fSIF_EstopDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_EstopDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_EstopDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_EstopDiscrepFault := FALSE;
    END_IF;
END_IF;

(* 2. Perimeter Interlock Gates Dual-Channel Consistency Check *)
IF (bSafetyGatesClosed_ChA XOR bSafetyGatesClosed_ChB) THEN
    fSIF_GateDiscrepTimer := fSIF_GateDiscrepTimer + fCycleTime_dt;
    IF fSIF_GateDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_GateDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_GateDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_GateDiscrepFault := FALSE;
    END_IF;
END_IF;

(* 3. Emergency Fast-Opening Hydraulic Accumulator Pressure Switches Check *)
IF (bHydraulicAccumOk_ChA XOR bHydraulicAccumOk_ChB) THEN
    fSIF_AccumDiscrepTimer := fSIF_AccumDiscrepTimer + fCycleTime_dt;
    IF fSIF_AccumDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_AccumDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_AccumDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_AccumDiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Strip Cobble Optical / Radar High-Speed Transducer Consistency Check *)
IF (bStripCobbleTrip_ChA XOR bStripCobbleTrip_ChB) THEN
    fSIF_CobbleDiscrepTimer := fSIF_CobbleDiscrepTimer + fCycleTime_dt;
    IF fSIF_CobbleDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_CobbleDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_CobbleDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_CobbleDiscrepFault := FALSE;
    END_IF;
END_IF;

(* 5. Roll Bite Mechanical Jam & Motor Locked Rotor Overload Check *)
IF (bRollBiteJamTrip_ChA XOR bRollBiteJamTrip_ChB) THEN
    fSIF_JamDiscrepTimer := fSIF_JamDiscrepTimer + fCycleTime_dt;
    IF fSIF_JamDiscrepTimer >= fSIF_DiscrepancyThreshold THEN
        bSIF_JamDiscrepFault := TRUE;
    END_IF;
ELSE
    fSIF_JamDiscrepTimer := 0.0;
    IF bReset THEN
        bSIF_JamDiscrepFault := FALSE;
    END_IF;
END_IF;

(* Stand F1 to F7 Hydraulic Cylinder High-Pressure Burst Protection *)
(* Stand F1 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF1_CylPressure_Cap_DS > 330.0) OR (fF1_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF1_RollForceLoadCell_DS > 42000.0) OR (fF1_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F2 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF2_CylPressure_Cap_DS > 330.0) OR (fF2_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF2_RollForceLoadCell_DS > 42000.0) OR (fF2_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F3 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF3_CylPressure_Cap_DS > 330.0) OR (fF3_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF3_RollForceLoadCell_DS > 42000.0) OR (fF3_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F4 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF4_CylPressure_Cap_DS > 330.0) OR (fF4_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF4_RollForceLoadCell_DS > 42000.0) OR (fF4_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F5 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF5_CylPressure_Cap_DS > 330.0) OR (fF5_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF5_RollForceLoadCell_DS > 42000.0) OR (fF5_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F6 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF6_CylPressure_Cap_DS > 330.0) OR (fF6_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF6_RollForceLoadCell_DS > 42000.0) OR (fF6_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;
(* Stand F7 Hydraulic Cylinder Overpressure Check [bar] *)
IF (fF7_CylPressure_Cap_DS > 330.0) OR (fF7_CylPressure_Cap_OS > 330.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF (fF7_RollForceLoadCell_DS > 42000.0) OR (fF7_RollForceLoadCell_OS > 42000.0) THEN
    bSIF_FastDumpLatched := TRUE;
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000040;
END_IF;

(* --- EVALUATE OVERALL SIF TRIP CONDITIONS --- *)
IF (NOT bSafetyEmergencyStop_ChA) OR (NOT bSafetyEmergencyStop_ChB) OR
   (NOT bSafetyGatesClosed_ChA)   OR (NOT bSafetyGatesClosed_ChB)   OR
   (NOT bHydraulicAccumOk_ChA)    OR (NOT bHydraulicAccumOk_ChB)    OR
   bStripCobbleTrip_ChA           OR bStripCobbleTrip_ChB           OR
   bRollBiteJamTrip_ChA           OR bRollBiteJamTrip_ChB           OR
   bSIF_EstopDiscrepFault         OR bSIF_GateDiscrepFault          OR
   bSIF_AccumDiscrepFault         OR bSIF_CobbleDiscrepFault        OR
   bSIF_JamDiscrepFault           OR bSIF_FastDumpLatched THEN
    bSIF_EmergencyGapTripActive   := TRUE;
    bSIF_FastDumpSolenoidsActive  := TRUE;
    bSIF_MillEmergencyCoastActive := TRUE;
    bSIF_SafetySystemHealthy      := FALSE;
    fSIF_FastDumpPulseStretcher   := 0.500; (* Hold dump active for 500 ms minimum *)
ELSE
    IF fSIF_FastDumpPulseStretcher > 0.0 THEN
        fSIF_FastDumpPulseStretcher  := fSIF_FastDumpPulseStretcher - fCycleTime_dt;
        bSIF_FastDumpSolenoidsActive := TRUE;
    ELSE
        fSIF_FastDumpPulseStretcher  := 0.0;
        bSIF_FastDumpSolenoidsActive := FALSE;
        bSIF_EmergencyGapTripActive  := FALSE;
        bSIF_MillEmergencyCoastActive:= FALSE;
        bSIF_SafetySystemHealthy     := TRUE;
    END_IF;
END_IF;

(* Assemble SIF Diagnostic Register Bitfield *)
dwSIF_FaultDiagnosticCode := 16#00000000;
IF (NOT bSafetyEmergencyStop_ChA) OR (NOT bSafetyEmergencyStop_ChB) THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000002;
END_IF;
IF (NOT bSafetyGatesClosed_ChA) OR (NOT bSafetyGatesClosed_ChB) THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000004;
END_IF;
IF (NOT bHydraulicAccumOk_ChA) OR (NOT bHydraulicAccumOk_ChB) THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000008;
END_IF;
IF bStripCobbleTrip_ChA OR bStripCobbleTrip_ChB THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000010;
END_IF;
IF bRollBiteJamTrip_ChA OR bRollBiteJamTrip_ChB THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000020;
END_IF;
IF bSIF_EstopDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000100;
END_IF;
IF bSIF_GateDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000200;
END_IF;
IF bSIF_AccumDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000400;
END_IF;
IF bSIF_CobbleDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00000800;
END_IF;
IF bSIF_JamDiscrepFault THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00001000;
END_IF;
IF bSIF_FastDumpLatched THEN
    dwSIF_FaultDiagnosticCode := dwSIF_FaultDiagnosticCode OR 16#00002000;
END_IF;
(* =================================================================================================== *)
(* PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* 4 Mission-Critical Sensor Triads: Thickness, Roll Force, Looper Tension, Finishing Temperature      *)
(* =================================================================================================== *)

(* --------------------------------------------------------------------------------------------------- *)
(* TRIAD 1: F7 EXIT GAMMA-RAY STRIP THICKNESS GAUGE [mm] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Pairwise Channel Difference Absolute Computations *)
fTempRealCalc1 := ABS(fTMR_ExitThickness_ChA - fTMR_ExitThickness_ChB); (* Delta AB *)
fTempRealCalc2 := ABS(fTMR_ExitThickness_ChB - fTMR_ExitThickness_ChC); (* Delta BC *)
fTempRealCalc3 := ABS(fTMR_ExitThickness_ChC - fTMR_ExitThickness_ChA); (* Delta CA *)

(* Channel A vs Channel B Discrepancy Filter *)
IF (fTempRealCalc1 > TMR1_Thickness_DiscrepancyLimit) AND bTMR_ExitThickHealthy_ChA AND bTMR_ExitThickHealthy_ChB THEN
    TMR1_Thickness_DiscrepTimer_AB := TMR1_Thickness_DiscrepTimer_AB + fCycleTime_dt;
    IF TMR1_Thickness_DiscrepTimer_AB >= 0.050 THEN
        bTMR1_Thickness_DiscrepAlarm_AB := TRUE;
    END_IF;
ELSE
    TMR1_Thickness_DiscrepTimer_AB := 0.0;
    IF bReset THEN
        bTMR1_Thickness_DiscrepAlarm_AB := FALSE;
    END_IF;
END_IF;

(* Channel B vs Channel C Discrepancy Filter *)
IF (fTempRealCalc2 > TMR1_Thickness_DiscrepancyLimit) AND bTMR_ExitThickHealthy_ChB AND bTMR_ExitThickHealthy_ChC THEN
    TMR1_Thickness_DiscrepTimer_BC := TMR1_Thickness_DiscrepTimer_BC + fCycleTime_dt;
    IF TMR1_Thickness_DiscrepTimer_BC >= 0.050 THEN
        bTMR1_Thickness_DiscrepAlarm_BC := TRUE;
    END_IF;
ELSE
    TMR1_Thickness_DiscrepTimer_BC := 0.0;
    IF bReset THEN
        bTMR1_Thickness_DiscrepAlarm_BC := FALSE;
    END_IF;
END_IF;

(* Channel C vs Channel A Discrepancy Filter *)
IF (fTempRealCalc3 > TMR1_Thickness_DiscrepancyLimit) AND bTMR_ExitThickHealthy_ChC AND bTMR_ExitThickHealthy_ChA THEN
    TMR1_Thickness_DiscrepTimer_CA := TMR1_Thickness_DiscrepTimer_CA + fCycleTime_dt;
    IF TMR1_Thickness_DiscrepTimer_CA >= 0.050 THEN
        bTMR1_Thickness_DiscrepAlarm_CA := TRUE;
    END_IF;
ELSE
    TMR1_Thickness_DiscrepTimer_CA := 0.0;
    IF bReset THEN
        bTMR1_Thickness_DiscrepAlarm_CA := FALSE;
    END_IF;
END_IF;

(* Redundant 2oo3 Voting & Fault-Tolerant Median Selection *)
IF bTMR_ExitThickHealthy_ChA AND bTMR_ExitThickHealthy_ChB AND bTMR_ExitThickHealthy_ChC AND (NOT bTMR1_Thickness_DiscrepAlarm_AB) AND (NOT bTMR1_Thickness_DiscrepAlarm_BC) AND (NOT bTMR1_Thickness_DiscrepAlarm_CA) THEN
    (* All 3 Channels Healthy & Agreeing — Median Computation *)
    nTMR1_Thickness_OperatingDegradeMode := 3;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    IF (fTMR_ExitThickness_ChA >= fTMR_ExitThickness_ChB AND fTMR_ExitThickness_ChA <= fTMR_ExitThickness_ChC) OR (fTMR_ExitThickness_ChA >= fTMR_ExitThickness_ChC AND fTMR_ExitThickness_ChA <= fTMR_ExitThickness_ChB) THEN
        TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChA;
    ELSIF (fTMR_ExitThickness_ChB >= fTMR_ExitThickness_ChA AND fTMR_ExitThickness_ChB <= fTMR_ExitThickness_ChC) OR (fTMR_ExitThickness_ChB >= fTMR_ExitThickness_ChC AND fTMR_ExitThickness_ChB <= fTMR_ExitThickness_ChA) THEN
        TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChB;
    ELSE
        TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChC;
    END_IF;
ELSIF bTMR_ExitThickHealthy_ChA AND bTMR_ExitThickHealthy_ChB AND ((NOT bTMR_ExitThickHealthy_ChC) OR bTMR1_Thickness_DiscrepAlarm_BC OR bTMR1_Thickness_DiscrepAlarm_CA) AND (NOT bTMR1_Thickness_DiscrepAlarm_AB) THEN
    (* Degraded Mode 2: Channel C Faulty, Average A and B *)
    nTMR1_Thickness_OperatingDegradeMode := 2;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := (fTMR_ExitThickness_ChA + fTMR_ExitThickness_ChB) * 0.5;
ELSIF bTMR_ExitThickHealthy_ChB AND bTMR_ExitThickHealthy_ChC AND ((NOT bTMR_ExitThickHealthy_ChA) OR bTMR1_Thickness_DiscrepAlarm_AB OR bTMR1_Thickness_DiscrepAlarm_CA) AND (NOT bTMR1_Thickness_DiscrepAlarm_BC) THEN
    (* Degraded Mode 2: Channel A Faulty, Average B and C *)
    nTMR1_Thickness_OperatingDegradeMode := 2;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := (fTMR_ExitThickness_ChB + fTMR_ExitThickness_ChC) * 0.5;
ELSIF bTMR_ExitThickHealthy_ChA AND bTMR_ExitThickHealthy_ChC AND ((NOT bTMR_ExitThickHealthy_ChB) OR bTMR1_Thickness_DiscrepAlarm_AB OR bTMR1_Thickness_DiscrepAlarm_BC) AND (NOT bTMR1_Thickness_DiscrepAlarm_CA) THEN
    (* Degraded Mode 2: Channel B Faulty, Average A and C *)
    nTMR1_Thickness_OperatingDegradeMode := 2;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := (fTMR_ExitThickness_ChA + fTMR_ExitThickness_ChC) * 0.5;
ELSIF bTMR_ExitThickHealthy_ChA AND (NOT bTMR_ExitThickHealthy_ChB) AND (NOT bTMR_ExitThickHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel A Healthy *)
    nTMR1_Thickness_OperatingDegradeMode := 1;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChA;
ELSIF bTMR_ExitThickHealthy_ChB AND (NOT bTMR_ExitThickHealthy_ChA) AND (NOT bTMR_ExitThickHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel B Healthy *)
    nTMR1_Thickness_OperatingDegradeMode := 1;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChB;
ELSIF bTMR_ExitThickHealthy_ChC AND (NOT bTMR_ExitThickHealthy_ChA) AND (NOT bTMR_ExitThickHealthy_ChB) THEN
    (* Degraded Mode 1: Sole Channel C Healthy *)
    nTMR1_Thickness_OperatingDegradeMode := 1;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChC;
ELSE
    (* Degraded Mode 0: All Channels Faulty or Divergent — Fail-Safe Assignment *)
    nTMR1_Thickness_OperatingDegradeMode := 0;
    bTMR1_Thickness_TriadFaultAlarm := TRUE;
    TMR1_Thickness_VotedValue := fRefExitThickness;
END_IF;

(* Slew Rate Limiting & Assignment to Functional Output *)
fTempRealCalc4 := TMR1_Thickness_VotedValue - fExitStripThicknessVoted;
IF fTempRealCalc4 > 0.010 THEN
    fExitStripThicknessVoted := fExitStripThicknessVoted + 0.010;
ELSIF fTempRealCalc4 < -(0.010) THEN
    fExitStripThicknessVoted := fExitStripThicknessVoted - 0.010;
ELSE
    fExitStripThicknessVoted := TMR1_Thickness_VotedValue;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* TRIAD 2: STAND F4 HEAVY ROLL FORCE LOAD CELL TRIAD [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Pairwise Channel Difference Absolute Computations *)
fTempRealCalc1 := ABS(fTMR_F4_RollForce_ChA - fTMR_F4_RollForce_ChB); (* Delta AB *)
fTempRealCalc2 := ABS(fTMR_F4_RollForce_ChB - fTMR_F4_RollForce_ChC); (* Delta BC *)
fTempRealCalc3 := ABS(fTMR_F4_RollForce_ChC - fTMR_F4_RollForce_ChA); (* Delta CA *)

(* Channel A vs Channel B Discrepancy Filter *)
IF (fTempRealCalc1 > TMR2_F4Force_DiscrepancyLimit) AND bTMR_F4_ForceHealthy_ChA AND bTMR_F4_ForceHealthy_ChB THEN
    TMR2_F4Force_DiscrepTimer_AB := TMR2_F4Force_DiscrepTimer_AB + fCycleTime_dt;
    IF TMR2_F4Force_DiscrepTimer_AB >= 0.050 THEN
        bTMR2_F4Force_DiscrepAlarm_AB := TRUE;
    END_IF;
ELSE
    TMR2_F4Force_DiscrepTimer_AB := 0.0;
    IF bReset THEN
        bTMR2_F4Force_DiscrepAlarm_AB := FALSE;
    END_IF;
END_IF;

(* Channel B vs Channel C Discrepancy Filter *)
IF (fTempRealCalc2 > TMR2_F4Force_DiscrepancyLimit) AND bTMR_F4_ForceHealthy_ChB AND bTMR_F4_ForceHealthy_ChC THEN
    TMR2_F4Force_DiscrepTimer_BC := TMR2_F4Force_DiscrepTimer_BC + fCycleTime_dt;
    IF TMR2_F4Force_DiscrepTimer_BC >= 0.050 THEN
        bTMR2_F4Force_DiscrepAlarm_BC := TRUE;
    END_IF;
ELSE
    TMR2_F4Force_DiscrepTimer_BC := 0.0;
    IF bReset THEN
        bTMR2_F4Force_DiscrepAlarm_BC := FALSE;
    END_IF;
END_IF;

(* Channel C vs Channel A Discrepancy Filter *)
IF (fTempRealCalc3 > TMR2_F4Force_DiscrepancyLimit) AND bTMR_F4_ForceHealthy_ChC AND bTMR_F4_ForceHealthy_ChA THEN
    TMR2_F4Force_DiscrepTimer_CA := TMR2_F4Force_DiscrepTimer_CA + fCycleTime_dt;
    IF TMR2_F4Force_DiscrepTimer_CA >= 0.050 THEN
        bTMR2_F4Force_DiscrepAlarm_CA := TRUE;
    END_IF;
ELSE
    TMR2_F4Force_DiscrepTimer_CA := 0.0;
    IF bReset THEN
        bTMR2_F4Force_DiscrepAlarm_CA := FALSE;
    END_IF;
END_IF;

(* Redundant 2oo3 Voting & Fault-Tolerant Median Selection *)
IF bTMR_F4_ForceHealthy_ChA AND bTMR_F4_ForceHealthy_ChB AND bTMR_F4_ForceHealthy_ChC AND (NOT bTMR2_F4Force_DiscrepAlarm_AB) AND (NOT bTMR2_F4Force_DiscrepAlarm_BC) AND (NOT bTMR2_F4Force_DiscrepAlarm_CA) THEN
    (* All 3 Channels Healthy & Agreeing — Median Computation *)
    nTMR2_F4Force_OperatingDegradeMode := 3;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    IF (fTMR_F4_RollForce_ChA >= fTMR_F4_RollForce_ChB AND fTMR_F4_RollForce_ChA <= fTMR_F4_RollForce_ChC) OR (fTMR_F4_RollForce_ChA >= fTMR_F4_RollForce_ChC AND fTMR_F4_RollForce_ChA <= fTMR_F4_RollForce_ChB) THEN
        TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChA;
    ELSIF (fTMR_F4_RollForce_ChB >= fTMR_F4_RollForce_ChA AND fTMR_F4_RollForce_ChB <= fTMR_F4_RollForce_ChC) OR (fTMR_F4_RollForce_ChB >= fTMR_F4_RollForce_ChC AND fTMR_F4_RollForce_ChB <= fTMR_F4_RollForce_ChA) THEN
        TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChB;
    ELSE
        TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChC;
    END_IF;
ELSIF bTMR_F4_ForceHealthy_ChA AND bTMR_F4_ForceHealthy_ChB AND ((NOT bTMR_F4_ForceHealthy_ChC) OR bTMR2_F4Force_DiscrepAlarm_BC OR bTMR2_F4Force_DiscrepAlarm_CA) AND (NOT bTMR2_F4Force_DiscrepAlarm_AB) THEN
    (* Degraded Mode 2: Channel C Faulty, Average A and B *)
    nTMR2_F4Force_OperatingDegradeMode := 2;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := (fTMR_F4_RollForce_ChA + fTMR_F4_RollForce_ChB) * 0.5;
ELSIF bTMR_F4_ForceHealthy_ChB AND bTMR_F4_ForceHealthy_ChC AND ((NOT bTMR_F4_ForceHealthy_ChA) OR bTMR2_F4Force_DiscrepAlarm_AB OR bTMR2_F4Force_DiscrepAlarm_CA) AND (NOT bTMR2_F4Force_DiscrepAlarm_BC) THEN
    (* Degraded Mode 2: Channel A Faulty, Average B and C *)
    nTMR2_F4Force_OperatingDegradeMode := 2;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := (fTMR_F4_RollForce_ChB + fTMR_F4_RollForce_ChC) * 0.5;
ELSIF bTMR_F4_ForceHealthy_ChA AND bTMR_F4_ForceHealthy_ChC AND ((NOT bTMR_F4_ForceHealthy_ChB) OR bTMR2_F4Force_DiscrepAlarm_AB OR bTMR2_F4Force_DiscrepAlarm_BC) AND (NOT bTMR2_F4Force_DiscrepAlarm_CA) THEN
    (* Degraded Mode 2: Channel B Faulty, Average A and C *)
    nTMR2_F4Force_OperatingDegradeMode := 2;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := (fTMR_F4_RollForce_ChA + fTMR_F4_RollForce_ChC) * 0.5;
ELSIF bTMR_F4_ForceHealthy_ChA AND (NOT bTMR_F4_ForceHealthy_ChB) AND (NOT bTMR_F4_ForceHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel A Healthy *)
    nTMR2_F4Force_OperatingDegradeMode := 1;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChA;
ELSIF bTMR_F4_ForceHealthy_ChB AND (NOT bTMR_F4_ForceHealthy_ChA) AND (NOT bTMR_F4_ForceHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel B Healthy *)
    nTMR2_F4Force_OperatingDegradeMode := 1;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChB;
ELSIF bTMR_F4_ForceHealthy_ChC AND (NOT bTMR_F4_ForceHealthy_ChA) AND (NOT bTMR_F4_ForceHealthy_ChB) THEN
    (* Degraded Mode 1: Sole Channel C Healthy *)
    nTMR2_F4Force_OperatingDegradeMode := 1;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChC;
ELSE
    (* Degraded Mode 0: All Channels Faulty or Divergent — Fail-Safe Assignment *)
    nTMR2_F4Force_OperatingDegradeMode := 0;
    bTMR2_F4Force_TriadFaultAlarm := TRUE;
    TMR2_F4Force_VotedValue := 28500.0;
END_IF;

(* Slew Rate Limiting & Assignment to Functional Output *)
fTempRealCalc4 := TMR2_F4Force_VotedValue - fF4_TotalRollForce_kN;
IF fTempRealCalc4 > 500.0 THEN
    fF4_TotalRollForce_kN := fF4_TotalRollForce_kN + 500.0;
ELSIF fTempRealCalc4 < -(500.0) THEN
    fF4_TotalRollForce_kN := fF4_TotalRollForce_kN - 500.0;
ELSE
    fF4_TotalRollForce_kN := TMR2_F4Force_VotedValue;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* TRIAD 3: LOOPER L3 CRITICAL INTER-STAND STRIP TENSION TRIAD [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Pairwise Channel Difference Absolute Computations *)
fTempRealCalc1 := ABS(fTMR_L3_Tension_ChA - fTMR_L3_Tension_ChB); (* Delta AB *)
fTempRealCalc2 := ABS(fTMR_L3_Tension_ChB - fTMR_L3_Tension_ChC); (* Delta BC *)
fTempRealCalc3 := ABS(fTMR_L3_Tension_ChC - fTMR_L3_Tension_ChA); (* Delta CA *)

(* Channel A vs Channel B Discrepancy Filter *)
IF (fTempRealCalc1 > TMR3_L3Tension_DiscrepancyLimit) AND bTMR_L3_TensionHealthy_ChA AND bTMR_L3_TensionHealthy_ChB THEN
    TMR3_L3Tension_DiscrepTimer_AB := TMR3_L3Tension_DiscrepTimer_AB + fCycleTime_dt;
    IF TMR3_L3Tension_DiscrepTimer_AB >= 0.050 THEN
        bTMR3_L3Tension_DiscrepAlarm_AB := TRUE;
    END_IF;
ELSE
    TMR3_L3Tension_DiscrepTimer_AB := 0.0;
    IF bReset THEN
        bTMR3_L3Tension_DiscrepAlarm_AB := FALSE;
    END_IF;
END_IF;

(* Channel B vs Channel C Discrepancy Filter *)
IF (fTempRealCalc2 > TMR3_L3Tension_DiscrepancyLimit) AND bTMR_L3_TensionHealthy_ChB AND bTMR_L3_TensionHealthy_ChC THEN
    TMR3_L3Tension_DiscrepTimer_BC := TMR3_L3Tension_DiscrepTimer_BC + fCycleTime_dt;
    IF TMR3_L3Tension_DiscrepTimer_BC >= 0.050 THEN
        bTMR3_L3Tension_DiscrepAlarm_BC := TRUE;
    END_IF;
ELSE
    TMR3_L3Tension_DiscrepTimer_BC := 0.0;
    IF bReset THEN
        bTMR3_L3Tension_DiscrepAlarm_BC := FALSE;
    END_IF;
END_IF;

(* Channel C vs Channel A Discrepancy Filter *)
IF (fTempRealCalc3 > TMR3_L3Tension_DiscrepancyLimit) AND bTMR_L3_TensionHealthy_ChC AND bTMR_L3_TensionHealthy_ChA THEN
    TMR3_L3Tension_DiscrepTimer_CA := TMR3_L3Tension_DiscrepTimer_CA + fCycleTime_dt;
    IF TMR3_L3Tension_DiscrepTimer_CA >= 0.050 THEN
        bTMR3_L3Tension_DiscrepAlarm_CA := TRUE;
    END_IF;
ELSE
    TMR3_L3Tension_DiscrepTimer_CA := 0.0;
    IF bReset THEN
        bTMR3_L3Tension_DiscrepAlarm_CA := FALSE;
    END_IF;
END_IF;

(* Redundant 2oo3 Voting & Fault-Tolerant Median Selection *)
IF bTMR_L3_TensionHealthy_ChA AND bTMR_L3_TensionHealthy_ChB AND bTMR_L3_TensionHealthy_ChC AND (NOT bTMR3_L3Tension_DiscrepAlarm_AB) AND (NOT bTMR3_L3Tension_DiscrepAlarm_BC) AND (NOT bTMR3_L3Tension_DiscrepAlarm_CA) THEN
    (* All 3 Channels Healthy & Agreeing — Median Computation *)
    nTMR3_L3Tension_OperatingDegradeMode := 3;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    IF (fTMR_L3_Tension_ChA >= fTMR_L3_Tension_ChB AND fTMR_L3_Tension_ChA <= fTMR_L3_Tension_ChC) OR (fTMR_L3_Tension_ChA >= fTMR_L3_Tension_ChC AND fTMR_L3_Tension_ChA <= fTMR_L3_Tension_ChB) THEN
        TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChA;
    ELSIF (fTMR_L3_Tension_ChB >= fTMR_L3_Tension_ChA AND fTMR_L3_Tension_ChB <= fTMR_L3_Tension_ChC) OR (fTMR_L3_Tension_ChB >= fTMR_L3_Tension_ChC AND fTMR_L3_Tension_ChB <= fTMR_L3_Tension_ChA) THEN
        TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChB;
    ELSE
        TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChC;
    END_IF;
ELSIF bTMR_L3_TensionHealthy_ChA AND bTMR_L3_TensionHealthy_ChB AND ((NOT bTMR_L3_TensionHealthy_ChC) OR bTMR3_L3Tension_DiscrepAlarm_BC OR bTMR3_L3Tension_DiscrepAlarm_CA) AND (NOT bTMR3_L3Tension_DiscrepAlarm_AB) THEN
    (* Degraded Mode 2: Channel C Faulty, Average A and B *)
    nTMR3_L3Tension_OperatingDegradeMode := 2;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := (fTMR_L3_Tension_ChA + fTMR_L3_Tension_ChB) * 0.5;
ELSIF bTMR_L3_TensionHealthy_ChB AND bTMR_L3_TensionHealthy_ChC AND ((NOT bTMR_L3_TensionHealthy_ChA) OR bTMR3_L3Tension_DiscrepAlarm_AB OR bTMR3_L3Tension_DiscrepAlarm_CA) AND (NOT bTMR3_L3Tension_DiscrepAlarm_BC) THEN
    (* Degraded Mode 2: Channel A Faulty, Average B and C *)
    nTMR3_L3Tension_OperatingDegradeMode := 2;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := (fTMR_L3_Tension_ChB + fTMR_L3_Tension_ChC) * 0.5;
ELSIF bTMR_L3_TensionHealthy_ChA AND bTMR_L3_TensionHealthy_ChC AND ((NOT bTMR_L3_TensionHealthy_ChB) OR bTMR3_L3Tension_DiscrepAlarm_AB OR bTMR3_L3Tension_DiscrepAlarm_BC) AND (NOT bTMR3_L3Tension_DiscrepAlarm_CA) THEN
    (* Degraded Mode 2: Channel B Faulty, Average A and C *)
    nTMR3_L3Tension_OperatingDegradeMode := 2;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := (fTMR_L3_Tension_ChA + fTMR_L3_Tension_ChC) * 0.5;
ELSIF bTMR_L3_TensionHealthy_ChA AND (NOT bTMR_L3_TensionHealthy_ChB) AND (NOT bTMR_L3_TensionHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel A Healthy *)
    nTMR3_L3Tension_OperatingDegradeMode := 1;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChA;
ELSIF bTMR_L3_TensionHealthy_ChB AND (NOT bTMR_L3_TensionHealthy_ChA) AND (NOT bTMR_L3_TensionHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel B Healthy *)
    nTMR3_L3Tension_OperatingDegradeMode := 1;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChB;
ELSIF bTMR_L3_TensionHealthy_ChC AND (NOT bTMR_L3_TensionHealthy_ChA) AND (NOT bTMR_L3_TensionHealthy_ChB) THEN
    (* Degraded Mode 1: Sole Channel C Healthy *)
    nTMR3_L3Tension_OperatingDegradeMode := 1;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChC;
ELSE
    (* Degraded Mode 0: All Channels Faulty or Divergent — Fail-Safe Assignment *)
    nTMR3_L3Tension_OperatingDegradeMode := 0;
    bTMR3_L3Tension_TriadFaultAlarm := TRUE;
    TMR3_L3Tension_VotedValue := 65.0;
END_IF;

(* Slew Rate Limiting & Assignment to Functional Output *)
fTempRealCalc4 := TMR3_L3Tension_VotedValue - fL3_StripTensionLoadCell;
IF fTempRealCalc4 > 5.0 THEN
    fL3_StripTensionLoadCell := fL3_StripTensionLoadCell + 5.0;
ELSIF fTempRealCalc4 < -(5.0) THEN
    fL3_StripTensionLoadCell := fL3_StripTensionLoadCell - 5.0;
ELSE
    fL3_StripTensionLoadCell := TMR3_L3Tension_VotedValue;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* TRIAD 4: F7 FINISHING DELIVERY TEMPERATURE (FDT) PYROMETER TRIAD [deg C] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Pairwise Channel Difference Absolute Computations *)
fTempRealCalc1 := ABS(fTMR_ExitTempFDT_ChA - fTMR_ExitTempFDT_ChB); (* Delta AB *)
fTempRealCalc2 := ABS(fTMR_ExitTempFDT_ChB - fTMR_ExitTempFDT_ChC); (* Delta BC *)
fTempRealCalc3 := ABS(fTMR_ExitTempFDT_ChC - fTMR_ExitTempFDT_ChA); (* Delta CA *)

(* Channel A vs Channel B Discrepancy Filter *)
IF (fTempRealCalc1 > TMR4_ExitPyrometer_DiscrepancyLimit) AND bTMR_ExitTempHealthy_ChA AND bTMR_ExitTempHealthy_ChB THEN
    TMR4_ExitPyrometer_DiscrepTimer_AB := TMR4_ExitPyrometer_DiscrepTimer_AB + fCycleTime_dt;
    IF TMR4_ExitPyrometer_DiscrepTimer_AB >= 0.050 THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_AB := TRUE;
    END_IF;
ELSE
    TMR4_ExitPyrometer_DiscrepTimer_AB := 0.0;
    IF bReset THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_AB := FALSE;
    END_IF;
END_IF;

(* Channel B vs Channel C Discrepancy Filter *)
IF (fTempRealCalc2 > TMR4_ExitPyrometer_DiscrepancyLimit) AND bTMR_ExitTempHealthy_ChB AND bTMR_ExitTempHealthy_ChC THEN
    TMR4_ExitPyrometer_DiscrepTimer_BC := TMR4_ExitPyrometer_DiscrepTimer_BC + fCycleTime_dt;
    IF TMR4_ExitPyrometer_DiscrepTimer_BC >= 0.050 THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_BC := TRUE;
    END_IF;
ELSE
    TMR4_ExitPyrometer_DiscrepTimer_BC := 0.0;
    IF bReset THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_BC := FALSE;
    END_IF;
END_IF;

(* Channel C vs Channel A Discrepancy Filter *)
IF (fTempRealCalc3 > TMR4_ExitPyrometer_DiscrepancyLimit) AND bTMR_ExitTempHealthy_ChC AND bTMR_ExitTempHealthy_ChA THEN
    TMR4_ExitPyrometer_DiscrepTimer_CA := TMR4_ExitPyrometer_DiscrepTimer_CA + fCycleTime_dt;
    IF TMR4_ExitPyrometer_DiscrepTimer_CA >= 0.050 THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_CA := TRUE;
    END_IF;
ELSE
    TMR4_ExitPyrometer_DiscrepTimer_CA := 0.0;
    IF bReset THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_CA := FALSE;
    END_IF;
END_IF;

(* Redundant 2oo3 Voting & Fault-Tolerant Median Selection *)
IF bTMR_ExitTempHealthy_ChA AND bTMR_ExitTempHealthy_ChB AND bTMR_ExitTempHealthy_ChC AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_AB) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_BC) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_CA) THEN
    (* All 3 Channels Healthy & Agreeing — Median Computation *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 3;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    IF (fTMR_ExitTempFDT_ChA >= fTMR_ExitTempFDT_ChB AND fTMR_ExitTempFDT_ChA <= fTMR_ExitTempFDT_ChC) OR (fTMR_ExitTempFDT_ChA >= fTMR_ExitTempFDT_ChC AND fTMR_ExitTempFDT_ChA <= fTMR_ExitTempFDT_ChB) THEN
        TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChA;
    ELSIF (fTMR_ExitTempFDT_ChB >= fTMR_ExitTempFDT_ChA AND fTMR_ExitTempFDT_ChB <= fTMR_ExitTempFDT_ChC) OR (fTMR_ExitTempFDT_ChB >= fTMR_ExitTempFDT_ChC AND fTMR_ExitTempFDT_ChB <= fTMR_ExitTempFDT_ChA) THEN
        TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChB;
    ELSE
        TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChC;
    END_IF;
ELSIF bTMR_ExitTempHealthy_ChA AND bTMR_ExitTempHealthy_ChB AND ((NOT bTMR_ExitTempHealthy_ChC) OR bTMR4_ExitPyrometer_DiscrepAlarm_BC OR bTMR4_ExitPyrometer_DiscrepAlarm_CA) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_AB) THEN
    (* Degraded Mode 2: Channel C Faulty, Average A and B *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 2;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := (fTMR_ExitTempFDT_ChA + fTMR_ExitTempFDT_ChB) * 0.5;
ELSIF bTMR_ExitTempHealthy_ChB AND bTMR_ExitTempHealthy_ChC AND ((NOT bTMR_ExitTempHealthy_ChA) OR bTMR4_ExitPyrometer_DiscrepAlarm_AB OR bTMR4_ExitPyrometer_DiscrepAlarm_CA) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_BC) THEN
    (* Degraded Mode 2: Channel A Faulty, Average B and C *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 2;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := (fTMR_ExitTempFDT_ChB + fTMR_ExitTempFDT_ChC) * 0.5;
ELSIF bTMR_ExitTempHealthy_ChA AND bTMR_ExitTempHealthy_ChC AND ((NOT bTMR_ExitTempHealthy_ChB) OR bTMR4_ExitPyrometer_DiscrepAlarm_AB OR bTMR4_ExitPyrometer_DiscrepAlarm_BC) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_CA) THEN
    (* Degraded Mode 2: Channel B Faulty, Average A and C *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 2;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := (fTMR_ExitTempFDT_ChA + fTMR_ExitTempFDT_ChC) * 0.5;
ELSIF bTMR_ExitTempHealthy_ChA AND (NOT bTMR_ExitTempHealthy_ChB) AND (NOT bTMR_ExitTempHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel A Healthy *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 1;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChA;
ELSIF bTMR_ExitTempHealthy_ChB AND (NOT bTMR_ExitTempHealthy_ChA) AND (NOT bTMR_ExitTempHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel B Healthy *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 1;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChB;
ELSIF bTMR_ExitTempHealthy_ChC AND (NOT bTMR_ExitTempHealthy_ChA) AND (NOT bTMR_ExitTempHealthy_ChB) THEN
    (* Degraded Mode 1: Sole Channel C Healthy *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 1;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChC;
ELSE
    (* Degraded Mode 0: All Channels Faulty or Divergent — Fail-Safe Assignment *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 0;
    bTMR4_ExitPyrometer_TriadFaultAlarm := TRUE;
    TMR4_ExitPyrometer_VotedValue := fRefFinishingTemp_FDT;
END_IF;

(* Slew Rate Limiting & Assignment to Functional Output *)
fTempRealCalc4 := TMR4_ExitPyrometer_VotedValue - fExitFinishingTempVoted_degC;
IF fTempRealCalc4 > 15.0 THEN
    fExitFinishingTempVoted_degC := fExitFinishingTempVoted_degC + 15.0;
ELSIF fTempRealCalc4 < -(15.0) THEN
    fExitFinishingTempVoted_degC := fExitFinishingTempVoted_degC - 15.0;
ELSE
    fExitFinishingTempVoted_degC := TMR4_ExitPyrometer_VotedValue;
END_IF;
(* =================================================================================================== *)
(* PHASE 3: BISRA GAUGE METER, ROLL ECCENTRICITY FILTERING & DYNAMIC HYDRAULIC AGC (F1 TO F7)          *)
(* Sims Hot Rolling Mechanics, Hitchcock Flattening, Feedforward Gauge Control & Non-Linear Servos    *)
(* =================================================================================================== *)

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F1: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 38.50 mm -> 24.00 mm | Modulus M = 5150.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F1 Summed Actual Total Roll Force [kN] *)
fF1_TotalRollForce_kN := fF1_RollForceLoadCell_DS + fF1_RollForceLoadCell_OS;
fTempRealCalc1 := fF1_RollForceLoadCell_DS - fF1_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F1 *)
fTempRealCalc2 := MAX(0.10, 38.500 - 24.000); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF1_WorkRollRadiusNominal * (1.0 + (fF1_HitchcockConstant * fF1_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F1 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 38.500 / MAX(0.5, 24.000)));
(* Strip Surface Speed at Stand F1 [m/s] *)
fTempRealCalc2 := (fF1_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF1_WorkRollRadiusNominal / 60000.0) * (1.0 + fF1_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F1 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF1_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF1_WorkRollRadiusNominal / fF1_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF1_EccentricityFilter_x1 := fF1_EccentricityFilter_x1 + (fF1_EccentricityFilter_x2 * fCycleTime_dt);
fF1_EccentricityFilter_x2 := fF1_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF1_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF1_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF1_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF1_RollEccentricityMag := SQRT((fF1_EccentricityFilter_x1 * fF1_EccentricityFilter_x1) + (fF1_EccentricityFilter_x2 * fF1_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF1_RollGapEccentricityComp := - (fF1_EccentricityFilter_x1 / fF1_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF1_RollGapEccentricityComp > 120.0 THEN
    fF1_RollGapEccentricityComp := 120.0;
ELSIF fF1_RollGapEccentricityComp < -120.0 THEN
    fF1_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F1 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF1_CylinderLVDT_Pos_DS + fF1_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF1_TotalRollForce_kN - 20000.0) / fF1_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF1_CalculatedCrown_C2 * 0.001) - (arrF1_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF1_CalculatedExitThick_h := fF1_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF1_RollGapEccentricityComp * 0.001);

(* Stand F1 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF1_CmdRollGapPosition_DS - fF1_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF1_CmdRollGapPosition_OS - fF1_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF1_CylPressure_Cap_DS));
fF1_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF1_CylPressure_Cap_OS));
fF1_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF1_CmdServoValve_DS > 40.0 THEN
    fF1_CmdServoValve_DS := 40.0;
ELSIF fF1_CmdServoValve_DS < -40.0 THEN
    fF1_CmdServoValve_DS := -40.0;
END_IF;
IF fF1_CmdServoValve_OS > 40.0 THEN
    fF1_CmdServoValve_OS := 40.0;
ELSIF fF1_CmdServoValve_OS < -40.0 THEN
    fF1_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F1 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF1_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF1_RollForceLoadCell_DS - fF1_RollForceLoadCell_OS) * 0.0125;
fF1_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF1_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF1_CmdWorkRollBending_DS > 260.0 THEN
    fF1_CmdWorkRollBending_DS := 260.0;
ELSIF fF1_CmdWorkRollBending_DS < 20.0 THEN
    fF1_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF1_CmdWorkRollBending_OS > 260.0 THEN
    fF1_CmdWorkRollBending_OS := 260.0;
ELSIF fF1_CmdWorkRollBending_OS < 20.0 THEN
    fF1_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF1_CmdWorkRollShiftPos := (fF1_CalculatedCrown_C4 * 1.45);
IF fF1_CmdWorkRollShiftPos > 150.0 THEN
    fF1_CmdWorkRollShiftPos := 150.0;
ELSIF fF1_CmdWorkRollShiftPos < -150.0 THEN
    fF1_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F2: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 24.00 mm -> 15.50 mm | Modulus M = 5500.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F2 Summed Actual Total Roll Force [kN] *)
fF2_TotalRollForce_kN := fF2_RollForceLoadCell_DS + fF2_RollForceLoadCell_OS;
fTempRealCalc1 := fF2_RollForceLoadCell_DS - fF2_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F2 *)
fTempRealCalc2 := MAX(0.10, 24.000 - 15.500); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF2_WorkRollRadiusNominal * (1.0 + (fF2_HitchcockConstant * fF2_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F2 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 24.000 / MAX(0.5, 15.500)));
(* Strip Surface Speed at Stand F2 [m/s] *)
fTempRealCalc2 := (fF2_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF2_WorkRollRadiusNominal / 60000.0) * (1.0 + fF2_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F2 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF2_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF2_WorkRollRadiusNominal / fF2_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF2_EccentricityFilter_x1 := fF2_EccentricityFilter_x1 + (fF2_EccentricityFilter_x2 * fCycleTime_dt);
fF2_EccentricityFilter_x2 := fF2_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF2_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF2_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF2_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF2_RollEccentricityMag := SQRT((fF2_EccentricityFilter_x1 * fF2_EccentricityFilter_x1) + (fF2_EccentricityFilter_x2 * fF2_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF2_RollGapEccentricityComp := - (fF2_EccentricityFilter_x1 / fF2_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF2_RollGapEccentricityComp > 120.0 THEN
    fF2_RollGapEccentricityComp := 120.0;
ELSIF fF2_RollGapEccentricityComp < -120.0 THEN
    fF2_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F2 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF2_CylinderLVDT_Pos_DS + fF2_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF2_TotalRollForce_kN - 20000.0) / fF2_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF2_CalculatedCrown_C2 * 0.001) - (arrF2_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF2_CalculatedExitThick_h := fF2_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF2_RollGapEccentricityComp * 0.001);

(* Stand F2 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF2_CmdRollGapPosition_DS - fF2_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF2_CmdRollGapPosition_OS - fF2_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF2_CylPressure_Cap_DS));
fF2_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF2_CylPressure_Cap_OS));
fF2_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF2_CmdServoValve_DS > 40.0 THEN
    fF2_CmdServoValve_DS := 40.0;
ELSIF fF2_CmdServoValve_DS < -40.0 THEN
    fF2_CmdServoValve_DS := -40.0;
END_IF;
IF fF2_CmdServoValve_OS > 40.0 THEN
    fF2_CmdServoValve_OS := 40.0;
ELSIF fF2_CmdServoValve_OS < -40.0 THEN
    fF2_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F2 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF2_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF2_RollForceLoadCell_DS - fF2_RollForceLoadCell_OS) * 0.0125;
fF2_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF2_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF2_CmdWorkRollBending_DS > 260.0 THEN
    fF2_CmdWorkRollBending_DS := 260.0;
ELSIF fF2_CmdWorkRollBending_DS < 20.0 THEN
    fF2_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF2_CmdWorkRollBending_OS > 260.0 THEN
    fF2_CmdWorkRollBending_OS := 260.0;
ELSIF fF2_CmdWorkRollBending_OS < 20.0 THEN
    fF2_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF2_CmdWorkRollShiftPos := (fF2_CalculatedCrown_C4 * 1.45);
IF fF2_CmdWorkRollShiftPos > 150.0 THEN
    fF2_CmdWorkRollShiftPos := 150.0;
ELSIF fF2_CmdWorkRollShiftPos < -150.0 THEN
    fF2_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F3: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 15.50 mm -> 9.80 mm | Modulus M = 5850.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F3 Summed Actual Total Roll Force [kN] *)
fF3_TotalRollForce_kN := fF3_RollForceLoadCell_DS + fF3_RollForceLoadCell_OS;
fTempRealCalc1 := fF3_RollForceLoadCell_DS - fF3_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F3 *)
fTempRealCalc2 := MAX(0.10, 15.500 - 9.800); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF3_WorkRollRadiusNominal * (1.0 + (fF3_HitchcockConstant * fF3_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F3 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 15.500 / MAX(0.5, 9.800)));
(* Strip Surface Speed at Stand F3 [m/s] *)
fTempRealCalc2 := (fF3_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF3_WorkRollRadiusNominal / 60000.0) * (1.0 + fF3_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F3 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF3_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF3_WorkRollRadiusNominal / fF3_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF3_EccentricityFilter_x1 := fF3_EccentricityFilter_x1 + (fF3_EccentricityFilter_x2 * fCycleTime_dt);
fF3_EccentricityFilter_x2 := fF3_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF3_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF3_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF3_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF3_RollEccentricityMag := SQRT((fF3_EccentricityFilter_x1 * fF3_EccentricityFilter_x1) + (fF3_EccentricityFilter_x2 * fF3_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF3_RollGapEccentricityComp := - (fF3_EccentricityFilter_x1 / fF3_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF3_RollGapEccentricityComp > 120.0 THEN
    fF3_RollGapEccentricityComp := 120.0;
ELSIF fF3_RollGapEccentricityComp < -120.0 THEN
    fF3_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F3 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF3_CylinderLVDT_Pos_DS + fF3_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF3_TotalRollForce_kN - 20000.0) / fF3_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF3_CalculatedCrown_C2 * 0.001) - (arrF3_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF3_CalculatedExitThick_h := fF3_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF3_RollGapEccentricityComp * 0.001);

(* Stand F3 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF3_CmdRollGapPosition_DS - fF3_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF3_CmdRollGapPosition_OS - fF3_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF3_CylPressure_Cap_DS));
fF3_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF3_CylPressure_Cap_OS));
fF3_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF3_CmdServoValve_DS > 40.0 THEN
    fF3_CmdServoValve_DS := 40.0;
ELSIF fF3_CmdServoValve_DS < -40.0 THEN
    fF3_CmdServoValve_DS := -40.0;
END_IF;
IF fF3_CmdServoValve_OS > 40.0 THEN
    fF3_CmdServoValve_OS := 40.0;
ELSIF fF3_CmdServoValve_OS < -40.0 THEN
    fF3_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F3 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF3_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF3_RollForceLoadCell_DS - fF3_RollForceLoadCell_OS) * 0.0125;
fF3_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF3_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF3_CmdWorkRollBending_DS > 260.0 THEN
    fF3_CmdWorkRollBending_DS := 260.0;
ELSIF fF3_CmdWorkRollBending_DS < 20.0 THEN
    fF3_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF3_CmdWorkRollBending_OS > 260.0 THEN
    fF3_CmdWorkRollBending_OS := 260.0;
ELSIF fF3_CmdWorkRollBending_OS < 20.0 THEN
    fF3_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF3_CmdWorkRollShiftPos := (fF3_CalculatedCrown_C4 * 1.45);
IF fF3_CmdWorkRollShiftPos > 150.0 THEN
    fF3_CmdWorkRollShiftPos := 150.0;
ELSIF fF3_CmdWorkRollShiftPos < -150.0 THEN
    fF3_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F4: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 9.80 mm -> 6.20 mm | Modulus M = 6200.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F4 Uses High-Integrity 2oo3 TMR Voted Total Roll Force *)
fF4_TotalRollForce_kN := fF4_TotalRollForce_kN; (* Assigned by TMR Triad 2 *)
fTempRealCalc1 := fF4_RollForceLoadCell_DS - fF4_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F4 *)
fTempRealCalc2 := MAX(0.10, 9.800 - 6.200); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF4_WorkRollRadiusNominal * (1.0 + (fF4_HitchcockConstant * fF4_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F4 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 9.800 / MAX(0.5, 6.200)));
(* Strip Surface Speed at Stand F4 [m/s] *)
fTempRealCalc2 := (fF4_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF4_WorkRollRadiusNominal / 60000.0) * (1.0 + fF4_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F4 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF4_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF4_WorkRollRadiusNominal / fF4_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF4_EccentricityFilter_x1 := fF4_EccentricityFilter_x1 + (fF4_EccentricityFilter_x2 * fCycleTime_dt);
fF4_EccentricityFilter_x2 := fF4_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF4_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF4_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF4_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF4_RollEccentricityMag := SQRT((fF4_EccentricityFilter_x1 * fF4_EccentricityFilter_x1) + (fF4_EccentricityFilter_x2 * fF4_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF4_RollGapEccentricityComp := - (fF4_EccentricityFilter_x1 / fF4_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF4_RollGapEccentricityComp > 120.0 THEN
    fF4_RollGapEccentricityComp := 120.0;
ELSIF fF4_RollGapEccentricityComp < -120.0 THEN
    fF4_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F4 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF4_CylinderLVDT_Pos_DS + fF4_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF4_TotalRollForce_kN - 20000.0) / fF4_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF4_CalculatedCrown_C2 * 0.001) - (arrF4_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF4_CalculatedExitThick_h := fF4_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF4_RollGapEccentricityComp * 0.001);

(* Stand F4 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF4_CmdRollGapPosition_DS - fF4_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF4_CmdRollGapPosition_OS - fF4_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF4_CylPressure_Cap_DS));
fF4_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF4_CylPressure_Cap_OS));
fF4_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF4_CmdServoValve_DS > 40.0 THEN
    fF4_CmdServoValve_DS := 40.0;
ELSIF fF4_CmdServoValve_DS < -40.0 THEN
    fF4_CmdServoValve_DS := -40.0;
END_IF;
IF fF4_CmdServoValve_OS > 40.0 THEN
    fF4_CmdServoValve_OS := 40.0;
ELSIF fF4_CmdServoValve_OS < -40.0 THEN
    fF4_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F4 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF4_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF4_RollForceLoadCell_DS - fF4_RollForceLoadCell_OS) * 0.0125;
fF4_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF4_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF4_CmdWorkRollBending_DS > 260.0 THEN
    fF4_CmdWorkRollBending_DS := 260.0;
ELSIF fF4_CmdWorkRollBending_DS < 20.0 THEN
    fF4_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF4_CmdWorkRollBending_OS > 260.0 THEN
    fF4_CmdWorkRollBending_OS := 260.0;
ELSIF fF4_CmdWorkRollBending_OS < 20.0 THEN
    fF4_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF4_CmdWorkRollShiftPos := (fF4_CalculatedCrown_C4 * 1.45);
IF fF4_CmdWorkRollShiftPos > 150.0 THEN
    fF4_CmdWorkRollShiftPos := 150.0;
ELSIF fF4_CmdWorkRollShiftPos < -150.0 THEN
    fF4_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F5: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 6.20 mm -> 4.10 mm | Modulus M = 6550.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F5 Summed Actual Total Roll Force [kN] *)
fF5_TotalRollForce_kN := fF5_RollForceLoadCell_DS + fF5_RollForceLoadCell_OS;
fTempRealCalc1 := fF5_RollForceLoadCell_DS - fF5_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F5 *)
fTempRealCalc2 := MAX(0.10, 6.200 - 4.100); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF5_WorkRollRadiusNominal * (1.0 + (fF5_HitchcockConstant * fF5_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F5 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 6.200 / MAX(0.5, 4.100)));
(* Strip Surface Speed at Stand F5 [m/s] *)
fTempRealCalc2 := (fF5_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF5_WorkRollRadiusNominal / 60000.0) * (1.0 + fF5_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F5 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF5_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF5_WorkRollRadiusNominal / fF5_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF5_EccentricityFilter_x1 := fF5_EccentricityFilter_x1 + (fF5_EccentricityFilter_x2 * fCycleTime_dt);
fF5_EccentricityFilter_x2 := fF5_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF5_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF5_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF5_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF5_RollEccentricityMag := SQRT((fF5_EccentricityFilter_x1 * fF5_EccentricityFilter_x1) + (fF5_EccentricityFilter_x2 * fF5_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF5_RollGapEccentricityComp := - (fF5_EccentricityFilter_x1 / fF5_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF5_RollGapEccentricityComp > 120.0 THEN
    fF5_RollGapEccentricityComp := 120.0;
ELSIF fF5_RollGapEccentricityComp < -120.0 THEN
    fF5_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F5 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF5_CylinderLVDT_Pos_DS + fF5_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF5_TotalRollForce_kN - 20000.0) / fF5_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF5_CalculatedCrown_C2 * 0.001) - (arrF5_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF5_CalculatedExitThick_h := fF5_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF5_RollGapEccentricityComp * 0.001);

(* Stand F5 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF5_CmdRollGapPosition_DS - fF5_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF5_CmdRollGapPosition_OS - fF5_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF5_CylPressure_Cap_DS));
fF5_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF5_CylPressure_Cap_OS));
fF5_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF5_CmdServoValve_DS > 40.0 THEN
    fF5_CmdServoValve_DS := 40.0;
ELSIF fF5_CmdServoValve_DS < -40.0 THEN
    fF5_CmdServoValve_DS := -40.0;
END_IF;
IF fF5_CmdServoValve_OS > 40.0 THEN
    fF5_CmdServoValve_OS := 40.0;
ELSIF fF5_CmdServoValve_OS < -40.0 THEN
    fF5_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F5 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF5_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF5_RollForceLoadCell_DS - fF5_RollForceLoadCell_OS) * 0.0125;
fF5_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF5_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF5_CmdWorkRollBending_DS > 260.0 THEN
    fF5_CmdWorkRollBending_DS := 260.0;
ELSIF fF5_CmdWorkRollBending_DS < 20.0 THEN
    fF5_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF5_CmdWorkRollBending_OS > 260.0 THEN
    fF5_CmdWorkRollBending_OS := 260.0;
ELSIF fF5_CmdWorkRollBending_OS < 20.0 THEN
    fF5_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF5_CmdWorkRollShiftPos := (fF5_CalculatedCrown_C4 * 1.45);
IF fF5_CmdWorkRollShiftPos > 150.0 THEN
    fF5_CmdWorkRollShiftPos := 150.0;
ELSIF fF5_CmdWorkRollShiftPos < -150.0 THEN
    fF5_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F6: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 4.10 mm -> 3.00 mm | Modulus M = 6900.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F6 Summed Actual Total Roll Force [kN] *)
fF6_TotalRollForce_kN := fF6_RollForceLoadCell_DS + fF6_RollForceLoadCell_OS;
fTempRealCalc1 := fF6_RollForceLoadCell_DS - fF6_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F6 *)
fTempRealCalc2 := MAX(0.10, 4.100 - 3.000); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF6_WorkRollRadiusNominal * (1.0 + (fF6_HitchcockConstant * fF6_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F6 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 4.100 / MAX(0.5, 3.000)));
(* Strip Surface Speed at Stand F6 [m/s] *)
fTempRealCalc2 := (fF6_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF6_WorkRollRadiusNominal / 60000.0) * (1.0 + fF6_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F6 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF6_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF6_WorkRollRadiusNominal / fF6_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF6_EccentricityFilter_x1 := fF6_EccentricityFilter_x1 + (fF6_EccentricityFilter_x2 * fCycleTime_dt);
fF6_EccentricityFilter_x2 := fF6_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF6_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF6_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF6_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF6_RollEccentricityMag := SQRT((fF6_EccentricityFilter_x1 * fF6_EccentricityFilter_x1) + (fF6_EccentricityFilter_x2 * fF6_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF6_RollGapEccentricityComp := - (fF6_EccentricityFilter_x1 / fF6_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF6_RollGapEccentricityComp > 120.0 THEN
    fF6_RollGapEccentricityComp := 120.0;
ELSIF fF6_RollGapEccentricityComp < -120.0 THEN
    fF6_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F6 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF6_CylinderLVDT_Pos_DS + fF6_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF6_TotalRollForce_kN - 20000.0) / fF6_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF6_CalculatedCrown_C2 * 0.001) - (arrF6_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF6_CalculatedExitThick_h := fF6_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF6_RollGapEccentricityComp * 0.001);

(* Stand F6 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF6_CmdRollGapPosition_DS - fF6_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF6_CmdRollGapPosition_OS - fF6_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF6_CylPressure_Cap_DS));
fF6_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF6_CylPressure_Cap_OS));
fF6_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF6_CmdServoValve_DS > 40.0 THEN
    fF6_CmdServoValve_DS := 40.0;
ELSIF fF6_CmdServoValve_DS < -40.0 THEN
    fF6_CmdServoValve_DS := -40.0;
END_IF;
IF fF6_CmdServoValve_OS > 40.0 THEN
    fF6_CmdServoValve_OS := 40.0;
ELSIF fF6_CmdServoValve_OS < -40.0 THEN
    fF6_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F6 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF6_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF6_RollForceLoadCell_DS - fF6_RollForceLoadCell_OS) * 0.0125;
fF6_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF6_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF6_CmdWorkRollBending_DS > 260.0 THEN
    fF6_CmdWorkRollBending_DS := 260.0;
ELSIF fF6_CmdWorkRollBending_DS < 20.0 THEN
    fF6_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF6_CmdWorkRollBending_OS > 260.0 THEN
    fF6_CmdWorkRollBending_OS := 260.0;
ELSIF fF6_CmdWorkRollBending_OS < 20.0 THEN
    fF6_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF6_CmdWorkRollShiftPos := (fF6_CalculatedCrown_C4 * 1.45);
IF fF6_CmdWorkRollShiftPos > 150.0 THEN
    fF6_CmdWorkRollShiftPos := 150.0;
ELSIF fF6_CmdWorkRollShiftPos < -150.0 THEN
    fF6_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F7: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 3.00 mm -> 2.50 mm | Modulus M = 7250.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F7 Summed Actual Total Roll Force [kN] *)
fF7_TotalRollForce_kN := fF7_RollForceLoadCell_DS + fF7_RollForceLoadCell_OS;
fTempRealCalc1 := fF7_RollForceLoadCell_DS - fF7_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F7 *)
fTempRealCalc2 := MAX(0.10, 3.000 - 2.500); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF7_WorkRollRadiusNominal * (1.0 + (fF7_HitchcockConstant * fF7_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F7 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 3.000 / MAX(0.5, 2.500)));
(* Strip Surface Speed at Stand F7 [m/s] *)
fTempRealCalc2 := (fF7_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF7_WorkRollRadiusNominal / 60000.0) * (1.0 + fF7_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F7 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF7_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF7_WorkRollRadiusNominal / fF7_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF7_EccentricityFilter_x1 := fF7_EccentricityFilter_x1 + (fF7_EccentricityFilter_x2 * fCycleTime_dt);
fF7_EccentricityFilter_x2 := fF7_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF7_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF7_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF7_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF7_RollEccentricityMag := SQRT((fF7_EccentricityFilter_x1 * fF7_EccentricityFilter_x1) + (fF7_EccentricityFilter_x2 * fF7_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF7_RollGapEccentricityComp := - (fF7_EccentricityFilter_x1 / fF7_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF7_RollGapEccentricityComp > 120.0 THEN
    fF7_RollGapEccentricityComp := 120.0;
ELSIF fF7_RollGapEccentricityComp < -120.0 THEN
    fF7_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F7 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF7_CylinderLVDT_Pos_DS + fF7_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF7_TotalRollForce_kN - 20000.0) / fF7_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF7_CalculatedCrown_C2 * 0.001) - (arrF7_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF7_CalculatedExitThick_h := fF7_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF7_RollGapEccentricityComp * 0.001);

(* Stand F7 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF7_CmdRollGapPosition_DS - fF7_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF7_CmdRollGapPosition_OS - fF7_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF7_CylPressure_Cap_DS));
fF7_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF7_CylPressure_Cap_OS));
fF7_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF7_CmdServoValve_DS > 40.0 THEN
    fF7_CmdServoValve_DS := 40.0;
ELSIF fF7_CmdServoValve_DS < -40.0 THEN
    fF7_CmdServoValve_DS := -40.0;
END_IF;
IF fF7_CmdServoValve_OS > 40.0 THEN
    fF7_CmdServoValve_OS := 40.0;
ELSIF fF7_CmdServoValve_OS < -40.0 THEN
    fF7_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F7 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF7_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF7_RollForceLoadCell_DS - fF7_RollForceLoadCell_OS) * 0.0125;
fF7_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF7_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF7_CmdWorkRollBending_DS > 260.0 THEN
    fF7_CmdWorkRollBending_DS := 260.0;
ELSIF fF7_CmdWorkRollBending_DS < 20.0 THEN
    fF7_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF7_CmdWorkRollBending_OS > 260.0 THEN
    fF7_CmdWorkRollBending_OS := 260.0;
ELSIF fF7_CmdWorkRollBending_OS < 20.0 THEN
    fF7_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF7_CmdWorkRollShiftPos := (fF7_CalculatedCrown_C4 * 1.45);
IF fF7_CmdWorkRollShiftPos > 150.0 THEN
    fF7_CmdWorkRollShiftPos := 150.0;
ELSIF fF7_CmdWorkRollShiftPos < -150.0 THEN
    fF7_CmdWorkRollShiftPos := -150.0;
END_IF;

(* Exit Strip Thickness Error Calculation [um] *)
fExitStripThicknessError_um := (fExitStripThicknessVoted - fRefExitThickness) * 1000.0;
(* =================================================================================================== *)
(* PHASE 4: DYNAMIC INTER-STAND LOOPERS & 2D WORK ROLL THERMAL CROWN / BENDING OBSERVER                *)
(* Loopers L1 to L6 Dynamics, Tension Observer, 112-Node Finite-Difference Heat Diffusion & Legendre    *)
(* =================================================================================================== *)

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L1: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F1 TO F2)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL1_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL1_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL1_CylinderBoreDiameter * fL1_CylinderBoreDiameter * 0.25) - (fL1_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL1_CylinderBoreDiameter * fL1_CylinderBoreDiameter - fL1_CylinderRodDiameter * fL1_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL1_ArmDeadWeight_kg * 9.81 * (fL1_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL1_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL1_TensionFilter_State := fL1_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL1_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF1_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL1_EstimatedSpecificTension := (fL1_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL1_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL1_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL1_TargetLooperAngle - fL1_LooperArmAngle; (* Angle Error [deg] *)
fL1_AngleIntegralError := LIMIT(-25.0, fL1_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL1_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL1_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL1_TargetSpecificTension - fL1_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL1_TensionIntegralError := LIMIT(-50.0, fL1_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL1_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL1_TensionIntegralError * 0.12), 25.0);
fF2_CmdMainMotorSpeedTrim := fL1_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L2: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F2 TO F3)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL2_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL2_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL2_CylinderBoreDiameter * fL2_CylinderBoreDiameter * 0.25) - (fL2_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL2_CylinderBoreDiameter * fL2_CylinderBoreDiameter - fL2_CylinderRodDiameter * fL2_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL2_ArmDeadWeight_kg * 9.81 * (fL2_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL2_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL2_TensionFilter_State := fL2_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL2_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF2_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL2_EstimatedSpecificTension := (fL2_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL2_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL2_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL2_TargetLooperAngle - fL2_LooperArmAngle; (* Angle Error [deg] *)
fL2_AngleIntegralError := LIMIT(-25.0, fL2_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL2_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL2_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL2_TargetSpecificTension - fL2_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL2_TensionIntegralError := LIMIT(-50.0, fL2_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL2_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL2_TensionIntegralError * 0.12), 25.0);
fF3_CmdMainMotorSpeedTrim := fL2_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L3: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F3 TO F4)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL3_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL3_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL3_CylinderBoreDiameter * fL3_CylinderBoreDiameter * 0.25) - (fL3_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL3_CylinderBoreDiameter * fL3_CylinderBoreDiameter - fL3_CylinderRodDiameter * fL3_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL3_ArmDeadWeight_kg * 9.81 * (fL3_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL3_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL3_TensionFilter_State := fL3_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL3_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF3_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL3_EstimatedSpecificTension := (fL3_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL3_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL3_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL3_TargetLooperAngle - fL3_LooperArmAngle; (* Angle Error [deg] *)
fL3_AngleIntegralError := LIMIT(-25.0, fL3_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL3_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL3_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL3_TargetSpecificTension - fL3_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL3_TensionIntegralError := LIMIT(-50.0, fL3_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL3_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL3_TensionIntegralError * 0.12), 25.0);
fF4_CmdMainMotorSpeedTrim := fL3_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L4: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F4 TO F5)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL4_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL4_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL4_CylinderBoreDiameter * fL4_CylinderBoreDiameter * 0.25) - (fL4_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL4_CylinderBoreDiameter * fL4_CylinderBoreDiameter - fL4_CylinderRodDiameter * fL4_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL4_ArmDeadWeight_kg * 9.81 * (fL4_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL4_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL4_TensionFilter_State := fL4_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL4_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF4_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL4_EstimatedSpecificTension := (fL4_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL4_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL4_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL4_TargetLooperAngle - fL4_LooperArmAngle; (* Angle Error [deg] *)
fL4_AngleIntegralError := LIMIT(-25.0, fL4_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL4_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL4_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL4_TargetSpecificTension - fL4_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL4_TensionIntegralError := LIMIT(-50.0, fL4_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL4_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL4_TensionIntegralError * 0.12), 25.0);
fF5_CmdMainMotorSpeedTrim := fL4_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L5: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F5 TO F6)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL5_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL5_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL5_CylinderBoreDiameter * fL5_CylinderBoreDiameter * 0.25) - (fL5_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL5_CylinderBoreDiameter * fL5_CylinderBoreDiameter - fL5_CylinderRodDiameter * fL5_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL5_ArmDeadWeight_kg * 9.81 * (fL5_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL5_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL5_TensionFilter_State := fL5_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL5_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF5_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL5_EstimatedSpecificTension := (fL5_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL5_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL5_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL5_TargetLooperAngle - fL5_LooperArmAngle; (* Angle Error [deg] *)
fL5_AngleIntegralError := LIMIT(-25.0, fL5_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL5_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL5_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL5_TargetSpecificTension - fL5_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL5_TensionIntegralError := LIMIT(-50.0, fL5_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL5_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL5_TensionIntegralError * 0.12), 25.0);
fF6_CmdMainMotorSpeedTrim := fL5_CmdDownstreamSpeedTrim;

(* --------------------------------------------------------------------------------------------------- *)
(* LOOPER L6: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F6 TO F7)             *)
(* --------------------------------------------------------------------------------------------------- *)
fTempRealCalc1 := fL6_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)
fTempRealCalc2 := ((fL6_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL6_CylinderBoreDiameter * fL6_CylinderBoreDiameter * 0.25) - (fL6_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL6_CylinderBoreDiameter * fL6_CylinderBoreDiameter - fL6_CylinderRodDiameter * fL6_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)
fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)
fTempRealCalc4 := fL6_ArmDeadWeight_kg * 9.81 * (fL6_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)
fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)
fTempRealCalc1 := 2.0 * fL6_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;
fL6_TensionFilter_State := fL6_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL6_TensionFilter_State) * (fCycleTime_dt / 0.025));
fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF6_CalculatedExitThick_h); (* Strip Area [mm2] *)
fL6_EstimatedSpecificTension := (fL6_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)
fL6_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL6_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)
fTempRealCalc1 := fL6_TargetLooperAngle - fL6_LooperArmAngle; (* Angle Error [deg] *)
fL6_AngleIntegralError := LIMIT(-25.0, fL6_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);
fL6_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL6_AngleIntegralError * 0.45), 40.0);
fTempRealCalc2 := fL6_TargetSpecificTension - fL6_EstimatedSpecificTension; (* Tension Error [MPa] *)
fL6_TensionIntegralError := LIMIT(-50.0, fL6_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);
fL6_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL6_TensionIntegralError * 0.12), 25.0);
fF7_CmdMainMotorSpeedTrim := fL6_CmdDownstreamSpeedTrim;

(* =================================================================================================== *)
(* 2D WORK ROLL THERMAL CROWN & WEAR MODEL (16 AXIAL BARREL SLICES PER STAND, F1 TO F7)                 *)
(* Radial Heat Diffusion, Strip Contact Influx, Spray Convective Extraction & Archard Wear              *)
(* =================================================================================================== *)
(* Stand F1: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F1 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[1] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[1] - arrF1_RollTemp_Surface[1]) * 18.5;
arrF1_RollTemp_Surface[1] := arrF1_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[1] := arrF1_RollTemp_Core[1] + (((arrF1_RollTemp_Surface[1] - arrF1_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[1] := arrF1_RollWearProfile_um[1] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[1] := arrF1_ThermalCrownProfile_um[1] - arrF1_RollWearProfile_um[1];
(* Stand F1 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[2] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[2] - arrF1_RollTemp_Surface[2]) * 18.5;
arrF1_RollTemp_Surface[2] := arrF1_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[2] := arrF1_RollTemp_Core[2] + (((arrF1_RollTemp_Surface[2] - arrF1_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[2] := arrF1_RollWearProfile_um[2] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[2] := arrF1_ThermalCrownProfile_um[2] - arrF1_RollWearProfile_um[2];
(* Stand F1 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[3] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[3] - arrF1_RollTemp_Surface[3]) * 18.5;
arrF1_RollTemp_Surface[3] := arrF1_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[3] := arrF1_RollTemp_Core[3] + (((arrF1_RollTemp_Surface[3] - arrF1_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[3] := arrF1_RollWearProfile_um[3] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[3] := arrF1_ThermalCrownProfile_um[3] - arrF1_RollWearProfile_um[3];
(* Stand F1 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[4] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[4] - arrF1_RollTemp_Surface[4]) * 18.5;
arrF1_RollTemp_Surface[4] := arrF1_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[4] := arrF1_RollTemp_Core[4] + (((arrF1_RollTemp_Surface[4] - arrF1_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[4] := arrF1_RollWearProfile_um[4] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[4] := arrF1_ThermalCrownProfile_um[4] - arrF1_RollWearProfile_um[4];
(* Stand F1 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[5] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[5] - arrF1_RollTemp_Surface[5]) * 18.5;
arrF1_RollTemp_Surface[5] := arrF1_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[5] := arrF1_RollTemp_Core[5] + (((arrF1_RollTemp_Surface[5] - arrF1_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[5] := arrF1_RollWearProfile_um[5] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[5] := arrF1_ThermalCrownProfile_um[5] - arrF1_RollWearProfile_um[5];
(* Stand F1 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[6] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[6] - arrF1_RollTemp_Surface[6]) * 18.5;
arrF1_RollTemp_Surface[6] := arrF1_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[6] := arrF1_RollTemp_Core[6] + (((arrF1_RollTemp_Surface[6] - arrF1_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[6] := arrF1_RollWearProfile_um[6] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[6] := arrF1_ThermalCrownProfile_um[6] - arrF1_RollWearProfile_um[6];
(* Stand F1 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[7] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[7] - arrF1_RollTemp_Surface[7]) * 18.5;
arrF1_RollTemp_Surface[7] := arrF1_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[7] := arrF1_RollTemp_Core[7] + (((arrF1_RollTemp_Surface[7] - arrF1_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[7] := arrF1_RollWearProfile_um[7] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[7] := arrF1_ThermalCrownProfile_um[7] - arrF1_RollWearProfile_um[7];
(* Stand F1 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[8] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[8] - arrF1_RollTemp_Surface[8]) * 18.5;
arrF1_RollTemp_Surface[8] := arrF1_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[8] := arrF1_RollTemp_Core[8] + (((arrF1_RollTemp_Surface[8] - arrF1_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[8] := arrF1_RollWearProfile_um[8] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[8] := arrF1_ThermalCrownProfile_um[8] - arrF1_RollWearProfile_um[8];
(* Stand F1 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[9] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[9] - arrF1_RollTemp_Surface[9]) * 18.5;
arrF1_RollTemp_Surface[9] := arrF1_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[9] := arrF1_RollTemp_Core[9] + (((arrF1_RollTemp_Surface[9] - arrF1_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[9] := arrF1_RollWearProfile_um[9] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[9] := arrF1_ThermalCrownProfile_um[9] - arrF1_RollWearProfile_um[9];
(* Stand F1 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[10] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[10] - arrF1_RollTemp_Surface[10]) * 18.5;
arrF1_RollTemp_Surface[10] := arrF1_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[10] := arrF1_RollTemp_Core[10] + (((arrF1_RollTemp_Surface[10] - arrF1_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[10] := arrF1_RollWearProfile_um[10] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[10] := arrF1_ThermalCrownProfile_um[10] - arrF1_RollWearProfile_um[10];
(* Stand F1 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[11] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[11] - arrF1_RollTemp_Surface[11]) * 18.5;
arrF1_RollTemp_Surface[11] := arrF1_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[11] := arrF1_RollTemp_Core[11] + (((arrF1_RollTemp_Surface[11] - arrF1_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[11] := arrF1_RollWearProfile_um[11] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[11] := arrF1_ThermalCrownProfile_um[11] - arrF1_RollWearProfile_um[11];
(* Stand F1 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[12] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[12] - arrF1_RollTemp_Surface[12]) * 18.5;
arrF1_RollTemp_Surface[12] := arrF1_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[12] := arrF1_RollTemp_Core[12] + (((arrF1_RollTemp_Surface[12] - arrF1_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[12] := arrF1_RollWearProfile_um[12] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[12] := arrF1_ThermalCrownProfile_um[12] - arrF1_RollWearProfile_um[12];
(* Stand F1 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[13] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[13] - arrF1_RollTemp_Surface[13]) * 18.5;
arrF1_RollTemp_Surface[13] := arrF1_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[13] := arrF1_RollTemp_Core[13] + (((arrF1_RollTemp_Surface[13] - arrF1_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[13] := arrF1_RollWearProfile_um[13] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[13] := arrF1_ThermalCrownProfile_um[13] - arrF1_RollWearProfile_um[13];
(* Stand F1 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[14] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[14] - arrF1_RollTemp_Surface[14]) * 18.5;
arrF1_RollTemp_Surface[14] := arrF1_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[14] := arrF1_RollTemp_Core[14] + (((arrF1_RollTemp_Surface[14] - arrF1_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[14] := arrF1_RollWearProfile_um[14] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[14] := arrF1_ThermalCrownProfile_um[14] - arrF1_RollWearProfile_um[14];
(* Stand F1 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[15] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[15] - arrF1_RollTemp_Surface[15]) * 18.5;
arrF1_RollTemp_Surface[15] := arrF1_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[15] := arrF1_RollTemp_Core[15] + (((arrF1_RollTemp_Surface[15] - arrF1_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[15] := arrF1_RollWearProfile_um[15] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[15] := arrF1_ThermalCrownProfile_um[15] - arrF1_RollWearProfile_um[15];
(* Stand F1 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF1_RollTemp_Surface[16] - fF1_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF1_RollTemp_Core[16] - arrF1_RollTemp_Surface[16]) * 18.5;
arrF1_RollTemp_Surface[16] := arrF1_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF1_RollTemp_Core[16] := arrF1_RollTemp_Core[16] + (((arrF1_RollTemp_Surface[16] - arrF1_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF1_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF1_WorkRollRadiusNominal * (arrF1_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF1_RollWearProfile_um[16] := arrF1_RollWearProfile_um[16] + ((fRollWearCoefficient * fF1_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF1_NetRollProfile_um[16] := arrF1_ThermalCrownProfile_um[16] - arrF1_RollWearProfile_um[16];
(* Stand F1 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF1_CalculatedCrown_C2 := ((arrF1_NetRollProfile_um[8] + arrF1_NetRollProfile_um[9]) * 0.5) - ((arrF1_NetRollProfile_um[1] + arrF1_NetRollProfile_um[16]) * 0.5);
fF1_CalculatedCrown_C4 := ((arrF1_NetRollProfile_um[4] + arrF1_NetRollProfile_um[13]) * 0.5) - ((arrF1_NetRollProfile_um[1] + arrF1_NetRollProfile_um[8] + arrF1_NetRollProfile_um[9] + arrF1_NetRollProfile_um[16]) * 0.25);

(* Stand F2: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F2 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[1] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[1] - arrF2_RollTemp_Surface[1]) * 18.5;
arrF2_RollTemp_Surface[1] := arrF2_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[1] := arrF2_RollTemp_Core[1] + (((arrF2_RollTemp_Surface[1] - arrF2_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[1] := arrF2_RollWearProfile_um[1] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[1] := arrF2_ThermalCrownProfile_um[1] - arrF2_RollWearProfile_um[1];
(* Stand F2 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[2] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[2] - arrF2_RollTemp_Surface[2]) * 18.5;
arrF2_RollTemp_Surface[2] := arrF2_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[2] := arrF2_RollTemp_Core[2] + (((arrF2_RollTemp_Surface[2] - arrF2_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[2] := arrF2_RollWearProfile_um[2] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[2] := arrF2_ThermalCrownProfile_um[2] - arrF2_RollWearProfile_um[2];
(* Stand F2 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[3] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[3] - arrF2_RollTemp_Surface[3]) * 18.5;
arrF2_RollTemp_Surface[3] := arrF2_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[3] := arrF2_RollTemp_Core[3] + (((arrF2_RollTemp_Surface[3] - arrF2_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[3] := arrF2_RollWearProfile_um[3] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[3] := arrF2_ThermalCrownProfile_um[3] - arrF2_RollWearProfile_um[3];
(* Stand F2 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[4] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[4] - arrF2_RollTemp_Surface[4]) * 18.5;
arrF2_RollTemp_Surface[4] := arrF2_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[4] := arrF2_RollTemp_Core[4] + (((arrF2_RollTemp_Surface[4] - arrF2_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[4] := arrF2_RollWearProfile_um[4] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[4] := arrF2_ThermalCrownProfile_um[4] - arrF2_RollWearProfile_um[4];
(* Stand F2 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[5] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[5] - arrF2_RollTemp_Surface[5]) * 18.5;
arrF2_RollTemp_Surface[5] := arrF2_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[5] := arrF2_RollTemp_Core[5] + (((arrF2_RollTemp_Surface[5] - arrF2_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[5] := arrF2_RollWearProfile_um[5] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[5] := arrF2_ThermalCrownProfile_um[5] - arrF2_RollWearProfile_um[5];
(* Stand F2 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[6] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[6] - arrF2_RollTemp_Surface[6]) * 18.5;
arrF2_RollTemp_Surface[6] := arrF2_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[6] := arrF2_RollTemp_Core[6] + (((arrF2_RollTemp_Surface[6] - arrF2_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[6] := arrF2_RollWearProfile_um[6] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[6] := arrF2_ThermalCrownProfile_um[6] - arrF2_RollWearProfile_um[6];
(* Stand F2 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[7] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[7] - arrF2_RollTemp_Surface[7]) * 18.5;
arrF2_RollTemp_Surface[7] := arrF2_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[7] := arrF2_RollTemp_Core[7] + (((arrF2_RollTemp_Surface[7] - arrF2_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[7] := arrF2_RollWearProfile_um[7] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[7] := arrF2_ThermalCrownProfile_um[7] - arrF2_RollWearProfile_um[7];
(* Stand F2 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[8] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[8] - arrF2_RollTemp_Surface[8]) * 18.5;
arrF2_RollTemp_Surface[8] := arrF2_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[8] := arrF2_RollTemp_Core[8] + (((arrF2_RollTemp_Surface[8] - arrF2_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[8] := arrF2_RollWearProfile_um[8] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[8] := arrF2_ThermalCrownProfile_um[8] - arrF2_RollWearProfile_um[8];
(* Stand F2 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[9] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[9] - arrF2_RollTemp_Surface[9]) * 18.5;
arrF2_RollTemp_Surface[9] := arrF2_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[9] := arrF2_RollTemp_Core[9] + (((arrF2_RollTemp_Surface[9] - arrF2_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[9] := arrF2_RollWearProfile_um[9] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[9] := arrF2_ThermalCrownProfile_um[9] - arrF2_RollWearProfile_um[9];
(* Stand F2 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[10] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[10] - arrF2_RollTemp_Surface[10]) * 18.5;
arrF2_RollTemp_Surface[10] := arrF2_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[10] := arrF2_RollTemp_Core[10] + (((arrF2_RollTemp_Surface[10] - arrF2_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[10] := arrF2_RollWearProfile_um[10] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[10] := arrF2_ThermalCrownProfile_um[10] - arrF2_RollWearProfile_um[10];
(* Stand F2 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[11] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[11] - arrF2_RollTemp_Surface[11]) * 18.5;
arrF2_RollTemp_Surface[11] := arrF2_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[11] := arrF2_RollTemp_Core[11] + (((arrF2_RollTemp_Surface[11] - arrF2_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[11] := arrF2_RollWearProfile_um[11] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[11] := arrF2_ThermalCrownProfile_um[11] - arrF2_RollWearProfile_um[11];
(* Stand F2 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[12] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[12] - arrF2_RollTemp_Surface[12]) * 18.5;
arrF2_RollTemp_Surface[12] := arrF2_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[12] := arrF2_RollTemp_Core[12] + (((arrF2_RollTemp_Surface[12] - arrF2_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[12] := arrF2_RollWearProfile_um[12] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[12] := arrF2_ThermalCrownProfile_um[12] - arrF2_RollWearProfile_um[12];
(* Stand F2 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[13] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[13] - arrF2_RollTemp_Surface[13]) * 18.5;
arrF2_RollTemp_Surface[13] := arrF2_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[13] := arrF2_RollTemp_Core[13] + (((arrF2_RollTemp_Surface[13] - arrF2_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[13] := arrF2_RollWearProfile_um[13] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[13] := arrF2_ThermalCrownProfile_um[13] - arrF2_RollWearProfile_um[13];
(* Stand F2 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[14] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[14] - arrF2_RollTemp_Surface[14]) * 18.5;
arrF2_RollTemp_Surface[14] := arrF2_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[14] := arrF2_RollTemp_Core[14] + (((arrF2_RollTemp_Surface[14] - arrF2_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[14] := arrF2_RollWearProfile_um[14] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[14] := arrF2_ThermalCrownProfile_um[14] - arrF2_RollWearProfile_um[14];
(* Stand F2 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[15] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[15] - arrF2_RollTemp_Surface[15]) * 18.5;
arrF2_RollTemp_Surface[15] := arrF2_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[15] := arrF2_RollTemp_Core[15] + (((arrF2_RollTemp_Surface[15] - arrF2_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[15] := arrF2_RollWearProfile_um[15] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[15] := arrF2_ThermalCrownProfile_um[15] - arrF2_RollWearProfile_um[15];
(* Stand F2 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF2_RollTemp_Surface[16] - fF2_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF2_RollTemp_Core[16] - arrF2_RollTemp_Surface[16]) * 18.5;
arrF2_RollTemp_Surface[16] := arrF2_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF2_RollTemp_Core[16] := arrF2_RollTemp_Core[16] + (((arrF2_RollTemp_Surface[16] - arrF2_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF2_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF2_WorkRollRadiusNominal * (arrF2_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF2_RollWearProfile_um[16] := arrF2_RollWearProfile_um[16] + ((fRollWearCoefficient * fF2_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF2_NetRollProfile_um[16] := arrF2_ThermalCrownProfile_um[16] - arrF2_RollWearProfile_um[16];
(* Stand F2 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF2_CalculatedCrown_C2 := ((arrF2_NetRollProfile_um[8] + arrF2_NetRollProfile_um[9]) * 0.5) - ((arrF2_NetRollProfile_um[1] + arrF2_NetRollProfile_um[16]) * 0.5);
fF2_CalculatedCrown_C4 := ((arrF2_NetRollProfile_um[4] + arrF2_NetRollProfile_um[13]) * 0.5) - ((arrF2_NetRollProfile_um[1] + arrF2_NetRollProfile_um[8] + arrF2_NetRollProfile_um[9] + arrF2_NetRollProfile_um[16]) * 0.25);

(* Stand F3: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F3 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[1] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[1] - arrF3_RollTemp_Surface[1]) * 18.5;
arrF3_RollTemp_Surface[1] := arrF3_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[1] := arrF3_RollTemp_Core[1] + (((arrF3_RollTemp_Surface[1] - arrF3_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[1] := arrF3_RollWearProfile_um[1] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[1] := arrF3_ThermalCrownProfile_um[1] - arrF3_RollWearProfile_um[1];
(* Stand F3 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[2] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[2] - arrF3_RollTemp_Surface[2]) * 18.5;
arrF3_RollTemp_Surface[2] := arrF3_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[2] := arrF3_RollTemp_Core[2] + (((arrF3_RollTemp_Surface[2] - arrF3_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[2] := arrF3_RollWearProfile_um[2] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[2] := arrF3_ThermalCrownProfile_um[2] - arrF3_RollWearProfile_um[2];
(* Stand F3 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[3] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[3] - arrF3_RollTemp_Surface[3]) * 18.5;
arrF3_RollTemp_Surface[3] := arrF3_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[3] := arrF3_RollTemp_Core[3] + (((arrF3_RollTemp_Surface[3] - arrF3_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[3] := arrF3_RollWearProfile_um[3] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[3] := arrF3_ThermalCrownProfile_um[3] - arrF3_RollWearProfile_um[3];
(* Stand F3 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[4] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[4] - arrF3_RollTemp_Surface[4]) * 18.5;
arrF3_RollTemp_Surface[4] := arrF3_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[4] := arrF3_RollTemp_Core[4] + (((arrF3_RollTemp_Surface[4] - arrF3_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[4] := arrF3_RollWearProfile_um[4] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[4] := arrF3_ThermalCrownProfile_um[4] - arrF3_RollWearProfile_um[4];
(* Stand F3 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[5] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[5] - arrF3_RollTemp_Surface[5]) * 18.5;
arrF3_RollTemp_Surface[5] := arrF3_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[5] := arrF3_RollTemp_Core[5] + (((arrF3_RollTemp_Surface[5] - arrF3_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[5] := arrF3_RollWearProfile_um[5] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[5] := arrF3_ThermalCrownProfile_um[5] - arrF3_RollWearProfile_um[5];
(* Stand F3 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[6] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[6] - arrF3_RollTemp_Surface[6]) * 18.5;
arrF3_RollTemp_Surface[6] := arrF3_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[6] := arrF3_RollTemp_Core[6] + (((arrF3_RollTemp_Surface[6] - arrF3_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[6] := arrF3_RollWearProfile_um[6] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[6] := arrF3_ThermalCrownProfile_um[6] - arrF3_RollWearProfile_um[6];
(* Stand F3 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[7] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[7] - arrF3_RollTemp_Surface[7]) * 18.5;
arrF3_RollTemp_Surface[7] := arrF3_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[7] := arrF3_RollTemp_Core[7] + (((arrF3_RollTemp_Surface[7] - arrF3_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[7] := arrF3_RollWearProfile_um[7] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[7] := arrF3_ThermalCrownProfile_um[7] - arrF3_RollWearProfile_um[7];
(* Stand F3 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[8] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[8] - arrF3_RollTemp_Surface[8]) * 18.5;
arrF3_RollTemp_Surface[8] := arrF3_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[8] := arrF3_RollTemp_Core[8] + (((arrF3_RollTemp_Surface[8] - arrF3_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[8] := arrF3_RollWearProfile_um[8] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[8] := arrF3_ThermalCrownProfile_um[8] - arrF3_RollWearProfile_um[8];
(* Stand F3 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[9] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[9] - arrF3_RollTemp_Surface[9]) * 18.5;
arrF3_RollTemp_Surface[9] := arrF3_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[9] := arrF3_RollTemp_Core[9] + (((arrF3_RollTemp_Surface[9] - arrF3_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[9] := arrF3_RollWearProfile_um[9] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[9] := arrF3_ThermalCrownProfile_um[9] - arrF3_RollWearProfile_um[9];
(* Stand F3 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[10] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[10] - arrF3_RollTemp_Surface[10]) * 18.5;
arrF3_RollTemp_Surface[10] := arrF3_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[10] := arrF3_RollTemp_Core[10] + (((arrF3_RollTemp_Surface[10] - arrF3_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[10] := arrF3_RollWearProfile_um[10] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[10] := arrF3_ThermalCrownProfile_um[10] - arrF3_RollWearProfile_um[10];
(* Stand F3 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[11] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[11] - arrF3_RollTemp_Surface[11]) * 18.5;
arrF3_RollTemp_Surface[11] := arrF3_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[11] := arrF3_RollTemp_Core[11] + (((arrF3_RollTemp_Surface[11] - arrF3_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[11] := arrF3_RollWearProfile_um[11] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[11] := arrF3_ThermalCrownProfile_um[11] - arrF3_RollWearProfile_um[11];
(* Stand F3 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[12] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[12] - arrF3_RollTemp_Surface[12]) * 18.5;
arrF3_RollTemp_Surface[12] := arrF3_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[12] := arrF3_RollTemp_Core[12] + (((arrF3_RollTemp_Surface[12] - arrF3_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[12] := arrF3_RollWearProfile_um[12] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[12] := arrF3_ThermalCrownProfile_um[12] - arrF3_RollWearProfile_um[12];
(* Stand F3 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[13] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[13] - arrF3_RollTemp_Surface[13]) * 18.5;
arrF3_RollTemp_Surface[13] := arrF3_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[13] := arrF3_RollTemp_Core[13] + (((arrF3_RollTemp_Surface[13] - arrF3_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[13] := arrF3_RollWearProfile_um[13] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[13] := arrF3_ThermalCrownProfile_um[13] - arrF3_RollWearProfile_um[13];
(* Stand F3 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[14] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[14] - arrF3_RollTemp_Surface[14]) * 18.5;
arrF3_RollTemp_Surface[14] := arrF3_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[14] := arrF3_RollTemp_Core[14] + (((arrF3_RollTemp_Surface[14] - arrF3_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[14] := arrF3_RollWearProfile_um[14] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[14] := arrF3_ThermalCrownProfile_um[14] - arrF3_RollWearProfile_um[14];
(* Stand F3 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[15] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[15] - arrF3_RollTemp_Surface[15]) * 18.5;
arrF3_RollTemp_Surface[15] := arrF3_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[15] := arrF3_RollTemp_Core[15] + (((arrF3_RollTemp_Surface[15] - arrF3_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[15] := arrF3_RollWearProfile_um[15] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[15] := arrF3_ThermalCrownProfile_um[15] - arrF3_RollWearProfile_um[15];
(* Stand F3 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF3_RollTemp_Surface[16] - fF3_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF3_RollTemp_Core[16] - arrF3_RollTemp_Surface[16]) * 18.5;
arrF3_RollTemp_Surface[16] := arrF3_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF3_RollTemp_Core[16] := arrF3_RollTemp_Core[16] + (((arrF3_RollTemp_Surface[16] - arrF3_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF3_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF3_WorkRollRadiusNominal * (arrF3_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF3_RollWearProfile_um[16] := arrF3_RollWearProfile_um[16] + ((fRollWearCoefficient * fF3_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF3_NetRollProfile_um[16] := arrF3_ThermalCrownProfile_um[16] - arrF3_RollWearProfile_um[16];
(* Stand F3 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF3_CalculatedCrown_C2 := ((arrF3_NetRollProfile_um[8] + arrF3_NetRollProfile_um[9]) * 0.5) - ((arrF3_NetRollProfile_um[1] + arrF3_NetRollProfile_um[16]) * 0.5);
fF3_CalculatedCrown_C4 := ((arrF3_NetRollProfile_um[4] + arrF3_NetRollProfile_um[13]) * 0.5) - ((arrF3_NetRollProfile_um[1] + arrF3_NetRollProfile_um[8] + arrF3_NetRollProfile_um[9] + arrF3_NetRollProfile_um[16]) * 0.25);

(* Stand F4: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F4 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[1] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[1] - arrF4_RollTemp_Surface[1]) * 18.5;
arrF4_RollTemp_Surface[1] := arrF4_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[1] := arrF4_RollTemp_Core[1] + (((arrF4_RollTemp_Surface[1] - arrF4_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[1] := arrF4_RollWearProfile_um[1] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[1] := arrF4_ThermalCrownProfile_um[1] - arrF4_RollWearProfile_um[1];
(* Stand F4 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[2] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[2] - arrF4_RollTemp_Surface[2]) * 18.5;
arrF4_RollTemp_Surface[2] := arrF4_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[2] := arrF4_RollTemp_Core[2] + (((arrF4_RollTemp_Surface[2] - arrF4_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[2] := arrF4_RollWearProfile_um[2] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[2] := arrF4_ThermalCrownProfile_um[2] - arrF4_RollWearProfile_um[2];
(* Stand F4 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[3] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[3] - arrF4_RollTemp_Surface[3]) * 18.5;
arrF4_RollTemp_Surface[3] := arrF4_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[3] := arrF4_RollTemp_Core[3] + (((arrF4_RollTemp_Surface[3] - arrF4_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[3] := arrF4_RollWearProfile_um[3] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[3] := arrF4_ThermalCrownProfile_um[3] - arrF4_RollWearProfile_um[3];
(* Stand F4 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[4] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[4] - arrF4_RollTemp_Surface[4]) * 18.5;
arrF4_RollTemp_Surface[4] := arrF4_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[4] := arrF4_RollTemp_Core[4] + (((arrF4_RollTemp_Surface[4] - arrF4_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[4] := arrF4_RollWearProfile_um[4] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[4] := arrF4_ThermalCrownProfile_um[4] - arrF4_RollWearProfile_um[4];
(* Stand F4 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[5] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[5] - arrF4_RollTemp_Surface[5]) * 18.5;
arrF4_RollTemp_Surface[5] := arrF4_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[5] := arrF4_RollTemp_Core[5] + (((arrF4_RollTemp_Surface[5] - arrF4_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[5] := arrF4_RollWearProfile_um[5] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[5] := arrF4_ThermalCrownProfile_um[5] - arrF4_RollWearProfile_um[5];
(* Stand F4 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[6] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[6] - arrF4_RollTemp_Surface[6]) * 18.5;
arrF4_RollTemp_Surface[6] := arrF4_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[6] := arrF4_RollTemp_Core[6] + (((arrF4_RollTemp_Surface[6] - arrF4_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[6] := arrF4_RollWearProfile_um[6] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[6] := arrF4_ThermalCrownProfile_um[6] - arrF4_RollWearProfile_um[6];
(* Stand F4 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[7] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[7] - arrF4_RollTemp_Surface[7]) * 18.5;
arrF4_RollTemp_Surface[7] := arrF4_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[7] := arrF4_RollTemp_Core[7] + (((arrF4_RollTemp_Surface[7] - arrF4_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[7] := arrF4_RollWearProfile_um[7] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[7] := arrF4_ThermalCrownProfile_um[7] - arrF4_RollWearProfile_um[7];
(* Stand F4 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[8] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[8] - arrF4_RollTemp_Surface[8]) * 18.5;
arrF4_RollTemp_Surface[8] := arrF4_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[8] := arrF4_RollTemp_Core[8] + (((arrF4_RollTemp_Surface[8] - arrF4_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[8] := arrF4_RollWearProfile_um[8] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[8] := arrF4_ThermalCrownProfile_um[8] - arrF4_RollWearProfile_um[8];
(* Stand F4 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[9] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[9] - arrF4_RollTemp_Surface[9]) * 18.5;
arrF4_RollTemp_Surface[9] := arrF4_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[9] := arrF4_RollTemp_Core[9] + (((arrF4_RollTemp_Surface[9] - arrF4_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[9] := arrF4_RollWearProfile_um[9] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[9] := arrF4_ThermalCrownProfile_um[9] - arrF4_RollWearProfile_um[9];
(* Stand F4 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[10] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[10] - arrF4_RollTemp_Surface[10]) * 18.5;
arrF4_RollTemp_Surface[10] := arrF4_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[10] := arrF4_RollTemp_Core[10] + (((arrF4_RollTemp_Surface[10] - arrF4_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[10] := arrF4_RollWearProfile_um[10] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[10] := arrF4_ThermalCrownProfile_um[10] - arrF4_RollWearProfile_um[10];
(* Stand F4 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[11] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[11] - arrF4_RollTemp_Surface[11]) * 18.5;
arrF4_RollTemp_Surface[11] := arrF4_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[11] := arrF4_RollTemp_Core[11] + (((arrF4_RollTemp_Surface[11] - arrF4_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[11] := arrF4_RollWearProfile_um[11] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[11] := arrF4_ThermalCrownProfile_um[11] - arrF4_RollWearProfile_um[11];
(* Stand F4 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[12] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[12] - arrF4_RollTemp_Surface[12]) * 18.5;
arrF4_RollTemp_Surface[12] := arrF4_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[12] := arrF4_RollTemp_Core[12] + (((arrF4_RollTemp_Surface[12] - arrF4_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[12] := arrF4_RollWearProfile_um[12] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[12] := arrF4_ThermalCrownProfile_um[12] - arrF4_RollWearProfile_um[12];
(* Stand F4 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[13] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[13] - arrF4_RollTemp_Surface[13]) * 18.5;
arrF4_RollTemp_Surface[13] := arrF4_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[13] := arrF4_RollTemp_Core[13] + (((arrF4_RollTemp_Surface[13] - arrF4_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[13] := arrF4_RollWearProfile_um[13] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[13] := arrF4_ThermalCrownProfile_um[13] - arrF4_RollWearProfile_um[13];
(* Stand F4 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[14] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[14] - arrF4_RollTemp_Surface[14]) * 18.5;
arrF4_RollTemp_Surface[14] := arrF4_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[14] := arrF4_RollTemp_Core[14] + (((arrF4_RollTemp_Surface[14] - arrF4_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[14] := arrF4_RollWearProfile_um[14] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[14] := arrF4_ThermalCrownProfile_um[14] - arrF4_RollWearProfile_um[14];
(* Stand F4 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[15] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[15] - arrF4_RollTemp_Surface[15]) * 18.5;
arrF4_RollTemp_Surface[15] := arrF4_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[15] := arrF4_RollTemp_Core[15] + (((arrF4_RollTemp_Surface[15] - arrF4_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[15] := arrF4_RollWearProfile_um[15] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[15] := arrF4_ThermalCrownProfile_um[15] - arrF4_RollWearProfile_um[15];
(* Stand F4 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF4_RollTemp_Surface[16] - fF4_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF4_RollTemp_Core[16] - arrF4_RollTemp_Surface[16]) * 18.5;
arrF4_RollTemp_Surface[16] := arrF4_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF4_RollTemp_Core[16] := arrF4_RollTemp_Core[16] + (((arrF4_RollTemp_Surface[16] - arrF4_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF4_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF4_WorkRollRadiusNominal * (arrF4_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF4_RollWearProfile_um[16] := arrF4_RollWearProfile_um[16] + ((fRollWearCoefficient * fF4_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF4_NetRollProfile_um[16] := arrF4_ThermalCrownProfile_um[16] - arrF4_RollWearProfile_um[16];
(* Stand F4 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF4_CalculatedCrown_C2 := ((arrF4_NetRollProfile_um[8] + arrF4_NetRollProfile_um[9]) * 0.5) - ((arrF4_NetRollProfile_um[1] + arrF4_NetRollProfile_um[16]) * 0.5);
fF4_CalculatedCrown_C4 := ((arrF4_NetRollProfile_um[4] + arrF4_NetRollProfile_um[13]) * 0.5) - ((arrF4_NetRollProfile_um[1] + arrF4_NetRollProfile_um[8] + arrF4_NetRollProfile_um[9] + arrF4_NetRollProfile_um[16]) * 0.25);

(* Stand F5: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F5 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[1] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[1] - arrF5_RollTemp_Surface[1]) * 18.5;
arrF5_RollTemp_Surface[1] := arrF5_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[1] := arrF5_RollTemp_Core[1] + (((arrF5_RollTemp_Surface[1] - arrF5_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[1] := arrF5_RollWearProfile_um[1] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[1] := arrF5_ThermalCrownProfile_um[1] - arrF5_RollWearProfile_um[1];
(* Stand F5 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[2] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[2] - arrF5_RollTemp_Surface[2]) * 18.5;
arrF5_RollTemp_Surface[2] := arrF5_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[2] := arrF5_RollTemp_Core[2] + (((arrF5_RollTemp_Surface[2] - arrF5_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[2] := arrF5_RollWearProfile_um[2] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[2] := arrF5_ThermalCrownProfile_um[2] - arrF5_RollWearProfile_um[2];
(* Stand F5 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[3] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[3] - arrF5_RollTemp_Surface[3]) * 18.5;
arrF5_RollTemp_Surface[3] := arrF5_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[3] := arrF5_RollTemp_Core[3] + (((arrF5_RollTemp_Surface[3] - arrF5_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[3] := arrF5_RollWearProfile_um[3] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[3] := arrF5_ThermalCrownProfile_um[3] - arrF5_RollWearProfile_um[3];
(* Stand F5 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[4] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[4] - arrF5_RollTemp_Surface[4]) * 18.5;
arrF5_RollTemp_Surface[4] := arrF5_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[4] := arrF5_RollTemp_Core[4] + (((arrF5_RollTemp_Surface[4] - arrF5_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[4] := arrF5_RollWearProfile_um[4] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[4] := arrF5_ThermalCrownProfile_um[4] - arrF5_RollWearProfile_um[4];
(* Stand F5 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[5] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[5] - arrF5_RollTemp_Surface[5]) * 18.5;
arrF5_RollTemp_Surface[5] := arrF5_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[5] := arrF5_RollTemp_Core[5] + (((arrF5_RollTemp_Surface[5] - arrF5_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[5] := arrF5_RollWearProfile_um[5] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[5] := arrF5_ThermalCrownProfile_um[5] - arrF5_RollWearProfile_um[5];
(* Stand F5 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[6] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[6] - arrF5_RollTemp_Surface[6]) * 18.5;
arrF5_RollTemp_Surface[6] := arrF5_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[6] := arrF5_RollTemp_Core[6] + (((arrF5_RollTemp_Surface[6] - arrF5_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[6] := arrF5_RollWearProfile_um[6] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[6] := arrF5_ThermalCrownProfile_um[6] - arrF5_RollWearProfile_um[6];
(* Stand F5 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[7] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[7] - arrF5_RollTemp_Surface[7]) * 18.5;
arrF5_RollTemp_Surface[7] := arrF5_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[7] := arrF5_RollTemp_Core[7] + (((arrF5_RollTemp_Surface[7] - arrF5_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[7] := arrF5_RollWearProfile_um[7] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[7] := arrF5_ThermalCrownProfile_um[7] - arrF5_RollWearProfile_um[7];
(* Stand F5 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[8] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[8] - arrF5_RollTemp_Surface[8]) * 18.5;
arrF5_RollTemp_Surface[8] := arrF5_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[8] := arrF5_RollTemp_Core[8] + (((arrF5_RollTemp_Surface[8] - arrF5_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[8] := arrF5_RollWearProfile_um[8] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[8] := arrF5_ThermalCrownProfile_um[8] - arrF5_RollWearProfile_um[8];
(* Stand F5 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[9] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[9] - arrF5_RollTemp_Surface[9]) * 18.5;
arrF5_RollTemp_Surface[9] := arrF5_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[9] := arrF5_RollTemp_Core[9] + (((arrF5_RollTemp_Surface[9] - arrF5_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[9] := arrF5_RollWearProfile_um[9] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[9] := arrF5_ThermalCrownProfile_um[9] - arrF5_RollWearProfile_um[9];
(* Stand F5 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[10] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[10] - arrF5_RollTemp_Surface[10]) * 18.5;
arrF5_RollTemp_Surface[10] := arrF5_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[10] := arrF5_RollTemp_Core[10] + (((arrF5_RollTemp_Surface[10] - arrF5_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[10] := arrF5_RollWearProfile_um[10] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[10] := arrF5_ThermalCrownProfile_um[10] - arrF5_RollWearProfile_um[10];
(* Stand F5 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[11] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[11] - arrF5_RollTemp_Surface[11]) * 18.5;
arrF5_RollTemp_Surface[11] := arrF5_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[11] := arrF5_RollTemp_Core[11] + (((arrF5_RollTemp_Surface[11] - arrF5_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[11] := arrF5_RollWearProfile_um[11] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[11] := arrF5_ThermalCrownProfile_um[11] - arrF5_RollWearProfile_um[11];
(* Stand F5 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[12] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[12] - arrF5_RollTemp_Surface[12]) * 18.5;
arrF5_RollTemp_Surface[12] := arrF5_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[12] := arrF5_RollTemp_Core[12] + (((arrF5_RollTemp_Surface[12] - arrF5_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[12] := arrF5_RollWearProfile_um[12] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[12] := arrF5_ThermalCrownProfile_um[12] - arrF5_RollWearProfile_um[12];
(* Stand F5 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[13] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[13] - arrF5_RollTemp_Surface[13]) * 18.5;
arrF5_RollTemp_Surface[13] := arrF5_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[13] := arrF5_RollTemp_Core[13] + (((arrF5_RollTemp_Surface[13] - arrF5_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[13] := arrF5_RollWearProfile_um[13] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[13] := arrF5_ThermalCrownProfile_um[13] - arrF5_RollWearProfile_um[13];
(* Stand F5 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[14] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[14] - arrF5_RollTemp_Surface[14]) * 18.5;
arrF5_RollTemp_Surface[14] := arrF5_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[14] := arrF5_RollTemp_Core[14] + (((arrF5_RollTemp_Surface[14] - arrF5_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[14] := arrF5_RollWearProfile_um[14] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[14] := arrF5_ThermalCrownProfile_um[14] - arrF5_RollWearProfile_um[14];
(* Stand F5 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[15] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[15] - arrF5_RollTemp_Surface[15]) * 18.5;
arrF5_RollTemp_Surface[15] := arrF5_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[15] := arrF5_RollTemp_Core[15] + (((arrF5_RollTemp_Surface[15] - arrF5_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[15] := arrF5_RollWearProfile_um[15] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[15] := arrF5_ThermalCrownProfile_um[15] - arrF5_RollWearProfile_um[15];
(* Stand F5 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF5_RollTemp_Surface[16] - fF5_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF5_RollTemp_Core[16] - arrF5_RollTemp_Surface[16]) * 18.5;
arrF5_RollTemp_Surface[16] := arrF5_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF5_RollTemp_Core[16] := arrF5_RollTemp_Core[16] + (((arrF5_RollTemp_Surface[16] - arrF5_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF5_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF5_WorkRollRadiusNominal * (arrF5_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF5_RollWearProfile_um[16] := arrF5_RollWearProfile_um[16] + ((fRollWearCoefficient * fF5_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF5_NetRollProfile_um[16] := arrF5_ThermalCrownProfile_um[16] - arrF5_RollWearProfile_um[16];
(* Stand F5 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF5_CalculatedCrown_C2 := ((arrF5_NetRollProfile_um[8] + arrF5_NetRollProfile_um[9]) * 0.5) - ((arrF5_NetRollProfile_um[1] + arrF5_NetRollProfile_um[16]) * 0.5);
fF5_CalculatedCrown_C4 := ((arrF5_NetRollProfile_um[4] + arrF5_NetRollProfile_um[13]) * 0.5) - ((arrF5_NetRollProfile_um[1] + arrF5_NetRollProfile_um[8] + arrF5_NetRollProfile_um[9] + arrF5_NetRollProfile_um[16]) * 0.25);

(* Stand F6: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F6 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[1] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[1] - arrF6_RollTemp_Surface[1]) * 18.5;
arrF6_RollTemp_Surface[1] := arrF6_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[1] := arrF6_RollTemp_Core[1] + (((arrF6_RollTemp_Surface[1] - arrF6_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[1] := arrF6_RollWearProfile_um[1] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[1] := arrF6_ThermalCrownProfile_um[1] - arrF6_RollWearProfile_um[1];
(* Stand F6 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[2] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[2] - arrF6_RollTemp_Surface[2]) * 18.5;
arrF6_RollTemp_Surface[2] := arrF6_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[2] := arrF6_RollTemp_Core[2] + (((arrF6_RollTemp_Surface[2] - arrF6_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[2] := arrF6_RollWearProfile_um[2] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[2] := arrF6_ThermalCrownProfile_um[2] - arrF6_RollWearProfile_um[2];
(* Stand F6 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[3] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[3] - arrF6_RollTemp_Surface[3]) * 18.5;
arrF6_RollTemp_Surface[3] := arrF6_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[3] := arrF6_RollTemp_Core[3] + (((arrF6_RollTemp_Surface[3] - arrF6_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[3] := arrF6_RollWearProfile_um[3] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[3] := arrF6_ThermalCrownProfile_um[3] - arrF6_RollWearProfile_um[3];
(* Stand F6 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[4] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[4] - arrF6_RollTemp_Surface[4]) * 18.5;
arrF6_RollTemp_Surface[4] := arrF6_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[4] := arrF6_RollTemp_Core[4] + (((arrF6_RollTemp_Surface[4] - arrF6_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[4] := arrF6_RollWearProfile_um[4] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[4] := arrF6_ThermalCrownProfile_um[4] - arrF6_RollWearProfile_um[4];
(* Stand F6 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[5] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[5] - arrF6_RollTemp_Surface[5]) * 18.5;
arrF6_RollTemp_Surface[5] := arrF6_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[5] := arrF6_RollTemp_Core[5] + (((arrF6_RollTemp_Surface[5] - arrF6_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[5] := arrF6_RollWearProfile_um[5] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[5] := arrF6_ThermalCrownProfile_um[5] - arrF6_RollWearProfile_um[5];
(* Stand F6 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[6] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[6] - arrF6_RollTemp_Surface[6]) * 18.5;
arrF6_RollTemp_Surface[6] := arrF6_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[6] := arrF6_RollTemp_Core[6] + (((arrF6_RollTemp_Surface[6] - arrF6_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[6] := arrF6_RollWearProfile_um[6] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[6] := arrF6_ThermalCrownProfile_um[6] - arrF6_RollWearProfile_um[6];
(* Stand F6 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[7] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[7] - arrF6_RollTemp_Surface[7]) * 18.5;
arrF6_RollTemp_Surface[7] := arrF6_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[7] := arrF6_RollTemp_Core[7] + (((arrF6_RollTemp_Surface[7] - arrF6_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[7] := arrF6_RollWearProfile_um[7] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[7] := arrF6_ThermalCrownProfile_um[7] - arrF6_RollWearProfile_um[7];
(* Stand F6 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[8] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[8] - arrF6_RollTemp_Surface[8]) * 18.5;
arrF6_RollTemp_Surface[8] := arrF6_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[8] := arrF6_RollTemp_Core[8] + (((arrF6_RollTemp_Surface[8] - arrF6_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[8] := arrF6_RollWearProfile_um[8] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[8] := arrF6_ThermalCrownProfile_um[8] - arrF6_RollWearProfile_um[8];
(* Stand F6 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[9] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[9] - arrF6_RollTemp_Surface[9]) * 18.5;
arrF6_RollTemp_Surface[9] := arrF6_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[9] := arrF6_RollTemp_Core[9] + (((arrF6_RollTemp_Surface[9] - arrF6_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[9] := arrF6_RollWearProfile_um[9] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[9] := arrF6_ThermalCrownProfile_um[9] - arrF6_RollWearProfile_um[9];
(* Stand F6 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[10] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[10] - arrF6_RollTemp_Surface[10]) * 18.5;
arrF6_RollTemp_Surface[10] := arrF6_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[10] := arrF6_RollTemp_Core[10] + (((arrF6_RollTemp_Surface[10] - arrF6_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[10] := arrF6_RollWearProfile_um[10] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[10] := arrF6_ThermalCrownProfile_um[10] - arrF6_RollWearProfile_um[10];
(* Stand F6 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[11] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[11] - arrF6_RollTemp_Surface[11]) * 18.5;
arrF6_RollTemp_Surface[11] := arrF6_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[11] := arrF6_RollTemp_Core[11] + (((arrF6_RollTemp_Surface[11] - arrF6_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[11] := arrF6_RollWearProfile_um[11] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[11] := arrF6_ThermalCrownProfile_um[11] - arrF6_RollWearProfile_um[11];
(* Stand F6 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[12] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[12] - arrF6_RollTemp_Surface[12]) * 18.5;
arrF6_RollTemp_Surface[12] := arrF6_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[12] := arrF6_RollTemp_Core[12] + (((arrF6_RollTemp_Surface[12] - arrF6_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[12] := arrF6_RollWearProfile_um[12] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[12] := arrF6_ThermalCrownProfile_um[12] - arrF6_RollWearProfile_um[12];
(* Stand F6 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[13] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[13] - arrF6_RollTemp_Surface[13]) * 18.5;
arrF6_RollTemp_Surface[13] := arrF6_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[13] := arrF6_RollTemp_Core[13] + (((arrF6_RollTemp_Surface[13] - arrF6_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[13] := arrF6_RollWearProfile_um[13] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[13] := arrF6_ThermalCrownProfile_um[13] - arrF6_RollWearProfile_um[13];
(* Stand F6 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[14] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[14] - arrF6_RollTemp_Surface[14]) * 18.5;
arrF6_RollTemp_Surface[14] := arrF6_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[14] := arrF6_RollTemp_Core[14] + (((arrF6_RollTemp_Surface[14] - arrF6_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[14] := arrF6_RollWearProfile_um[14] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[14] := arrF6_ThermalCrownProfile_um[14] - arrF6_RollWearProfile_um[14];
(* Stand F6 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[15] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[15] - arrF6_RollTemp_Surface[15]) * 18.5;
arrF6_RollTemp_Surface[15] := arrF6_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[15] := arrF6_RollTemp_Core[15] + (((arrF6_RollTemp_Surface[15] - arrF6_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[15] := arrF6_RollWearProfile_um[15] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[15] := arrF6_ThermalCrownProfile_um[15] - arrF6_RollWearProfile_um[15];
(* Stand F6 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF6_RollTemp_Surface[16] - fF6_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF6_RollTemp_Core[16] - arrF6_RollTemp_Surface[16]) * 18.5;
arrF6_RollTemp_Surface[16] := arrF6_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF6_RollTemp_Core[16] := arrF6_RollTemp_Core[16] + (((arrF6_RollTemp_Surface[16] - arrF6_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF6_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF6_WorkRollRadiusNominal * (arrF6_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF6_RollWearProfile_um[16] := arrF6_RollWearProfile_um[16] + ((fRollWearCoefficient * fF6_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF6_NetRollProfile_um[16] := arrF6_ThermalCrownProfile_um[16] - arrF6_RollWearProfile_um[16];
(* Stand F6 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF6_CalculatedCrown_C2 := ((arrF6_NetRollProfile_um[8] + arrF6_NetRollProfile_um[9]) * 0.5) - ((arrF6_NetRollProfile_um[1] + arrF6_NetRollProfile_um[16]) * 0.5);
fF6_CalculatedCrown_C4 := ((arrF6_NetRollProfile_um[4] + arrF6_NetRollProfile_um[13]) * 0.5) - ((arrF6_NetRollProfile_um[1] + arrF6_NetRollProfile_um[8] + arrF6_NetRollProfile_um[9] + arrF6_NetRollProfile_um[16]) * 0.25);

(* Stand F7: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)
(* Stand F7 Slice #01 (z = -937.5 mm) *)
IF ABS(-937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[1] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[1] - arrF7_RollTemp_Surface[1]) * 18.5;
arrF7_RollTemp_Surface[1] := arrF7_RollTemp_Surface[1] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[1] := arrF7_RollTemp_Core[1] + (((arrF7_RollTemp_Surface[1] - arrF7_RollTemp_Core[1]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[1] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[1] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[1] := arrF7_RollWearProfile_um[1] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[1] := arrF7_ThermalCrownProfile_um[1] - arrF7_RollWearProfile_um[1];
(* Stand F7 Slice #02 (z = -812.5 mm) *)
IF ABS(-812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[2] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[2] - arrF7_RollTemp_Surface[2]) * 18.5;
arrF7_RollTemp_Surface[2] := arrF7_RollTemp_Surface[2] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[2] := arrF7_RollTemp_Core[2] + (((arrF7_RollTemp_Surface[2] - arrF7_RollTemp_Core[2]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[2] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[2] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[2] := arrF7_RollWearProfile_um[2] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[2] := arrF7_ThermalCrownProfile_um[2] - arrF7_RollWearProfile_um[2];
(* Stand F7 Slice #03 (z = -687.5 mm) *)
IF ABS(-687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[3] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[3] - arrF7_RollTemp_Surface[3]) * 18.5;
arrF7_RollTemp_Surface[3] := arrF7_RollTemp_Surface[3] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[3] := arrF7_RollTemp_Core[3] + (((arrF7_RollTemp_Surface[3] - arrF7_RollTemp_Core[3]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[3] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[3] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[3] := arrF7_RollWearProfile_um[3] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[3] := arrF7_ThermalCrownProfile_um[3] - arrF7_RollWearProfile_um[3];
(* Stand F7 Slice #04 (z = -562.5 mm) *)
IF ABS(-562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[4] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[4] - arrF7_RollTemp_Surface[4]) * 18.5;
arrF7_RollTemp_Surface[4] := arrF7_RollTemp_Surface[4] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[4] := arrF7_RollTemp_Core[4] + (((arrF7_RollTemp_Surface[4] - arrF7_RollTemp_Core[4]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[4] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[4] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[4] := arrF7_RollWearProfile_um[4] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[4] := arrF7_ThermalCrownProfile_um[4] - arrF7_RollWearProfile_um[4];
(* Stand F7 Slice #05 (z = -437.5 mm) *)
IF ABS(-437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[5] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[5] - arrF7_RollTemp_Surface[5]) * 18.5;
arrF7_RollTemp_Surface[5] := arrF7_RollTemp_Surface[5] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[5] := arrF7_RollTemp_Core[5] + (((arrF7_RollTemp_Surface[5] - arrF7_RollTemp_Core[5]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[5] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[5] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[5] := arrF7_RollWearProfile_um[5] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[5] := arrF7_ThermalCrownProfile_um[5] - arrF7_RollWearProfile_um[5];
(* Stand F7 Slice #06 (z = -312.5 mm) *)
IF ABS(-312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[6] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[6] - arrF7_RollTemp_Surface[6]) * 18.5;
arrF7_RollTemp_Surface[6] := arrF7_RollTemp_Surface[6] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[6] := arrF7_RollTemp_Core[6] + (((arrF7_RollTemp_Surface[6] - arrF7_RollTemp_Core[6]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[6] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[6] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[6] := arrF7_RollWearProfile_um[6] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[6] := arrF7_ThermalCrownProfile_um[6] - arrF7_RollWearProfile_um[6];
(* Stand F7 Slice #07 (z = -187.5 mm) *)
IF ABS(-187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[7] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[7] - arrF7_RollTemp_Surface[7]) * 18.5;
arrF7_RollTemp_Surface[7] := arrF7_RollTemp_Surface[7] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[7] := arrF7_RollTemp_Core[7] + (((arrF7_RollTemp_Surface[7] - arrF7_RollTemp_Core[7]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[7] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[7] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[7] := arrF7_RollWearProfile_um[7] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[7] := arrF7_ThermalCrownProfile_um[7] - arrF7_RollWearProfile_um[7];
(* Stand F7 Slice #08 (z = -62.5 mm) *)
IF ABS(-62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(-0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[8] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[8] - arrF7_RollTemp_Surface[8]) * 18.5;
arrF7_RollTemp_Surface[8] := arrF7_RollTemp_Surface[8] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[8] := arrF7_RollTemp_Core[8] + (((arrF7_RollTemp_Surface[8] - arrF7_RollTemp_Core[8]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[8] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[8] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[8] := arrF7_RollWearProfile_um[8] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[8] := arrF7_ThermalCrownProfile_um[8] - arrF7_RollWearProfile_um[8];
(* Stand F7 Slice #09 (z = +62.5 mm) *)
IF ABS(62.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.062, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[9] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[9] - arrF7_RollTemp_Surface[9]) * 18.5;
arrF7_RollTemp_Surface[9] := arrF7_RollTemp_Surface[9] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[9] := arrF7_RollTemp_Core[9] + (((arrF7_RollTemp_Surface[9] - arrF7_RollTemp_Core[9]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[9] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[9] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[9] := arrF7_RollWearProfile_um[9] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[9] := arrF7_ThermalCrownProfile_um[9] - arrF7_RollWearProfile_um[9];
(* Stand F7 Slice #10 (z = +187.5 mm) *)
IF ABS(187.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.188, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[10] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[10] - arrF7_RollTemp_Surface[10]) * 18.5;
arrF7_RollTemp_Surface[10] := arrF7_RollTemp_Surface[10] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[10] := arrF7_RollTemp_Core[10] + (((arrF7_RollTemp_Surface[10] - arrF7_RollTemp_Core[10]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[10] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[10] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[10] := arrF7_RollWearProfile_um[10] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[10] := arrF7_ThermalCrownProfile_um[10] - arrF7_RollWearProfile_um[10];
(* Stand F7 Slice #11 (z = +312.5 mm) *)
IF ABS(312.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.312, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[11] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[11] - arrF7_RollTemp_Surface[11]) * 18.5;
arrF7_RollTemp_Surface[11] := arrF7_RollTemp_Surface[11] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[11] := arrF7_RollTemp_Core[11] + (((arrF7_RollTemp_Surface[11] - arrF7_RollTemp_Core[11]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[11] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[11] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[11] := arrF7_RollWearProfile_um[11] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[11] := arrF7_ThermalCrownProfile_um[11] - arrF7_RollWearProfile_um[11];
(* Stand F7 Slice #12 (z = +437.5 mm) *)
IF ABS(437.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.438, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[12] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[12] - arrF7_RollTemp_Surface[12]) * 18.5;
arrF7_RollTemp_Surface[12] := arrF7_RollTemp_Surface[12] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[12] := arrF7_RollTemp_Core[12] + (((arrF7_RollTemp_Surface[12] - arrF7_RollTemp_Core[12]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[12] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[12] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[12] := arrF7_RollWearProfile_um[12] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[12] := arrF7_ThermalCrownProfile_um[12] - arrF7_RollWearProfile_um[12];
(* Stand F7 Slice #13 (z = +562.5 mm) *)
IF ABS(562.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.562, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[13] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[13] - arrF7_RollTemp_Surface[13]) * 18.5;
arrF7_RollTemp_Surface[13] := arrF7_RollTemp_Surface[13] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[13] := arrF7_RollTemp_Core[13] + (((arrF7_RollTemp_Surface[13] - arrF7_RollTemp_Core[13]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[13] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[13] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[13] := arrF7_RollWearProfile_um[13] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[13] := arrF7_ThermalCrownProfile_um[13] - arrF7_RollWearProfile_um[13];
(* Stand F7 Slice #14 (z = +687.5 mm) *)
IF ABS(687.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.688, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[14] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[14] - arrF7_RollTemp_Surface[14]) * 18.5;
arrF7_RollTemp_Surface[14] := arrF7_RollTemp_Surface[14] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[14] := arrF7_RollTemp_Core[14] + (((arrF7_RollTemp_Surface[14] - arrF7_RollTemp_Core[14]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[14] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[14] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[14] := arrF7_RollWearProfile_um[14] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[14] := arrF7_ThermalCrownProfile_um[14] - arrF7_RollWearProfile_um[14];
(* Stand F7 Slice #15 (z = +812.5 mm) *)
IF ABS(812.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.812, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[15] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[15] - arrF7_RollTemp_Surface[15]) * 18.5;
arrF7_RollTemp_Surface[15] := arrF7_RollTemp_Surface[15] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[15] := arrF7_RollTemp_Core[15] + (((arrF7_RollTemp_Surface[15] - arrF7_RollTemp_Core[15]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[15] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[15] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[15] := arrF7_RollWearProfile_um[15] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[15] := arrF7_ThermalCrownProfile_um[15] - arrF7_RollWearProfile_um[15];
(* Stand F7 Slice #16 (z = +937.5 mm) *)
IF ABS(937.5) <= (fRefExitWidth * 0.5) THEN
    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT(0.938, 2.0)); (* Strip Contact Heat [W/m2] *)
ELSE
    fTempRealCalc1 := 0.0; (* Outside Strip Width *)
END_IF;
fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF7_RollTemp_Surface[16] - fF7_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)
fTempRealCalc3 := (arrF7_RollTemp_Core[16] - arrF7_RollTemp_Surface[16]) * 18.5;
arrF7_RollTemp_Surface[16] := arrF7_RollTemp_Surface[16] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);
arrF7_RollTemp_Core[16] := arrF7_RollTemp_Core[16] + (((arrF7_RollTemp_Surface[16] - arrF7_RollTemp_Core[16]) * 0.085) * fCycleTime_dt);
arrF7_ThermalCrownProfile_um[16] := fThermalExpansionCoeffRoll * fF7_WorkRollRadiusNominal * (arrF7_RollTemp_Surface[16] - fReferenceAmbientTemp) * 1000.0;
arrF7_RollWearProfile_um[16] := arrF7_RollWearProfile_um[16] + ((fRollWearCoefficient * fF7_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);
arrF7_NetRollProfile_um[16] := arrF7_ThermalCrownProfile_um[16] - arrF7_RollWearProfile_um[16];
(* Stand F7 Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)
fF7_CalculatedCrown_C2 := ((arrF7_NetRollProfile_um[8] + arrF7_NetRollProfile_um[9]) * 0.5) - ((arrF7_NetRollProfile_um[1] + arrF7_NetRollProfile_um[16]) * 0.5);
fF7_CalculatedCrown_C4 := ((arrF7_NetRollProfile_um[4] + arrF7_NetRollProfile_um[13]) * 0.5) - ((arrF7_NetRollProfile_um[1] + arrF7_NetRollProfile_um[8] + arrF7_NetRollProfile_um[9] + arrF7_NetRollProfile_um[16]) * 0.25);

(* Exit Strip Profile Crown & Residual Flatness *)
fExitStripProfileCrownC2_um := fF7_CalculatedCrown_C2;
fExitStripProfileCrownC4_um := fF7_CalculatedCrown_C4;
fExitStripResidualFlatness_I := ((fExitStripProfileCrownC2_um - fRefStripTargetCrown_C2) * 1.25) + (fExitStripProfileCrownC4_um * 0.85);

(* Multi-Zone Strip Cooling Spray Controls *)
fTempRealCalc1 := fExitFinishingTempVoted_degC - fRefFinishingTemp_FDT;
fDescalingHeaderControlCmd := 100.0;
fInterstandCoolingDuty_F1F2 := LIMIT(10.0, 50.0 + (fTempRealCalc1 * 0.8), 100.0);
fInterstandCoolingDuty_F2F3 := LIMIT(10.0, 50.0 + (fTempRealCalc1 * 0.8), 100.0);
fInterstandCoolingDuty_F3F4 := LIMIT(10.0, 45.0 + (fTempRealCalc1 * 0.7), 100.0);
fInterstandCoolingDuty_F4F5 := LIMIT(10.0, 40.0 + (fTempRealCalc1 * 0.6), 100.0);
fInterstandCoolingDuty_F5F6 := LIMIT(10.0, 35.0 + (fTempRealCalc1 * 0.5), 100.0);
fInterstandCoolingDuty_F6F7 := LIMIT(10.0, 30.0 + (fTempRealCalc1 * 0.4), 100.0);
(* =================================================================================================== *)
(* PHASE 5: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (14x14 DISCRETE SYSTEM)             *)
(* x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k], Luenberger Innovation State Correction            *)
(* =================================================================================================== *)

(* Step 1: Populate Measured Process Deviation Vector y_meas[1..14] *)
y_output_meas[1] := fF1_CalculatedExitThick_h - 24.000; (* Stand F1 Thickness Deviation [mm] *)
y_output_meas[2] := fF2_CalculatedExitThick_h - 15.500; (* Stand F2 Thickness Deviation [mm] *)
y_output_meas[3] := fF3_CalculatedExitThick_h - 9.800; (* Stand F3 Thickness Deviation [mm] *)
y_output_meas[4] := fF4_CalculatedExitThick_h - 6.200; (* Stand F4 Thickness Deviation [mm] *)
y_output_meas[5] := fF5_CalculatedExitThick_h - 4.100; (* Stand F5 Thickness Deviation [mm] *)
y_output_meas[6] := fF6_CalculatedExitThick_h - 3.000; (* Stand F6 Thickness Deviation [mm] *)
y_output_meas[7] := fF7_CalculatedExitThick_h - 2.500; (* Stand F7 Thickness Deviation [mm] *)
y_output_meas[8] := fL1_EstimatedSpecificTension - fL1_TargetSpecificTension; (* Looper L1 Tension Error [MPa] *)
y_output_meas[9] := fL2_EstimatedSpecificTension - fL2_TargetSpecificTension; (* Looper L2 Tension Error [MPa] *)
y_output_meas[10] := fL3_EstimatedSpecificTension - fL3_TargetSpecificTension; (* Looper L3 Tension Error [MPa] *)
y_output_meas[11] := fL4_EstimatedSpecificTension - fL4_TargetSpecificTension; (* Looper L4 Tension Error [MPa] *)
y_output_meas[12] := fL5_EstimatedSpecificTension - fL5_TargetSpecificTension; (* Looper L5 Tension Error [MPa] *)
y_output_meas[13] := fL6_EstimatedSpecificTension - fL6_TargetSpecificTension; (* Looper L6 Tension Error [MPa] *)
y_output_meas[14] := fExitFinishingTempVoted_degC - fRefFinishingTemp_FDT; (* F7 Exit Delivery Temp Error [deg C] *)

(* Step 2: Populate Active Actuator Control Vector u_control[1..14] *)
u_control[1] := (fF1_CmdRollGapPosition_DS + fF1_CmdRollGapPosition_OS) * 0.5 - fF1_DatumZeroGap_S0;
u_control[2] := (fF2_CmdRollGapPosition_DS + fF2_CmdRollGapPosition_OS) * 0.5 - fF2_DatumZeroGap_S0;
u_control[3] := (fF3_CmdRollGapPosition_DS + fF3_CmdRollGapPosition_OS) * 0.5 - fF3_DatumZeroGap_S0;
u_control[4] := (fF4_CmdRollGapPosition_DS + fF4_CmdRollGapPosition_OS) * 0.5 - fF4_DatumZeroGap_S0;
u_control[5] := (fF5_CmdRollGapPosition_DS + fF5_CmdRollGapPosition_OS) * 0.5 - fF5_DatumZeroGap_S0;
u_control[6] := (fF6_CmdRollGapPosition_DS + fF6_CmdRollGapPosition_OS) * 0.5 - fF6_DatumZeroGap_S0;
u_control[7] := (fF7_CmdRollGapPosition_DS + fF7_CmdRollGapPosition_OS) * 0.5 - fF7_DatumZeroGap_S0;
u_control[8] := fF1_CmdMainMotorSpeedTrim;
u_control[9] := fF2_CmdMainMotorSpeedTrim;
u_control[10] := fF3_CmdMainMotorSpeedTrim;
u_control[11] := fF4_CmdMainMotorSpeedTrim;
u_control[12] := fF5_CmdMainMotorSpeedTrim;
u_control[13] := fF6_CmdMainMotorSpeedTrim;
u_control[14] := fF7_CmdMainMotorSpeedTrim;

(* Step 3: Compute Model Estimated Output y_est = C*x + D*u and Residual Error e = y_meas - y_est *)
y_output_est[1] := (matC_Row1[1] * x_state[1]) + (matD_Row1[1] * u_control[1]);
y_residual_error[1] := y_output_meas[1] - y_output_est[1];
y_output_est[2] := (matC_Row2[2] * x_state[2]) + (matD_Row2[2] * u_control[2]);
y_residual_error[2] := y_output_meas[2] - y_output_est[2];
y_output_est[3] := (matC_Row3[3] * x_state[3]) + (matD_Row3[3] * u_control[3]);
y_residual_error[3] := y_output_meas[3] - y_output_est[3];
y_output_est[4] := (matC_Row4[4] * x_state[4]) + (matD_Row4[4] * u_control[4]);
y_residual_error[4] := y_output_meas[4] - y_output_est[4];
y_output_est[5] := (matC_Row5[5] * x_state[5]) + (matD_Row5[5] * u_control[5]);
y_residual_error[5] := y_output_meas[5] - y_output_est[5];
y_output_est[6] := (matC_Row6[6] * x_state[6]) + (matD_Row6[6] * u_control[6]);
y_residual_error[6] := y_output_meas[6] - y_output_est[6];
y_output_est[7] := (matC_Row7[7] * x_state[7]) + (matD_Row7[7] * u_control[7]);
y_residual_error[7] := y_output_meas[7] - y_output_est[7];
y_output_est[8] := (matC_Row8[8] * x_state[8]);
y_residual_error[8] := y_output_meas[8] - y_output_est[8];
y_output_est[9] := (matC_Row9[9] * x_state[9]);
y_residual_error[9] := y_output_meas[9] - y_output_est[9];
y_output_est[10] := (matC_Row10[10] * x_state[10]);
y_residual_error[10] := y_output_meas[10] - y_output_est[10];
y_output_est[11] := (matC_Row11[11] * x_state[11]);
y_residual_error[11] := y_output_meas[11] - y_output_est[11];
y_output_est[12] := (matC_Row12[12] * x_state[12]);
y_residual_error[12] := y_output_meas[12] - y_output_est[12];
y_output_est[13] := (matC_Row13[13] * x_state[13]);
y_residual_error[13] := y_output_meas[13] - y_output_est[13];
y_output_est[14] := (matC_Row14[14] * x_state[14]);
y_residual_error[14] := y_output_meas[14] - y_output_est[14];

(* Step 4: Luenberger Innovation Observer State Correction: x_hat = x + L*e *)
x_state_hat[1] := x_state[1] + (matL_Row1[1] * y_residual_error[1]) + (matL_Row1[2] * y_residual_error[2]);
x_state_hat[2] := x_state[2] + (matL_Row2[1] * y_residual_error[1]) + (matL_Row2[2] * y_residual_error[2]) + (matL_Row2[3] * y_residual_error[3]);
x_state_hat[3] := x_state[3] + (matL_Row3[2] * y_residual_error[2]) + (matL_Row3[3] * y_residual_error[3]) + (matL_Row3[4] * y_residual_error[4]);
x_state_hat[4] := x_state[4] + (matL_Row4[3] * y_residual_error[3]) + (matL_Row4[4] * y_residual_error[4]) + (matL_Row4[5] * y_residual_error[5]);
x_state_hat[5] := x_state[5] + (matL_Row5[4] * y_residual_error[4]) + (matL_Row5[5] * y_residual_error[5]) + (matL_Row5[6] * y_residual_error[6]);
x_state_hat[6] := x_state[6] + (matL_Row6[5] * y_residual_error[5]) + (matL_Row6[6] * y_residual_error[6]) + (matL_Row6[7] * y_residual_error[7]);
x_state_hat[7] := x_state[7] + (matL_Row7[6] * y_residual_error[6]) + (matL_Row7[7] * y_residual_error[7]) + (matL_Row7[8] * y_residual_error[8]);
x_state_hat[8] := x_state[8] + (matL_Row8[7] * y_residual_error[7]) + (matL_Row8[8] * y_residual_error[8]) + (matL_Row8[9] * y_residual_error[9]);
x_state_hat[9] := x_state[9] + (matL_Row9[8] * y_residual_error[8]) + (matL_Row9[9] * y_residual_error[9]) + (matL_Row9[10] * y_residual_error[10]);
x_state_hat[10] := x_state[10] + (matL_Row10[9] * y_residual_error[9]) + (matL_Row10[10] * y_residual_error[10]) + (matL_Row10[11] * y_residual_error[11]);
x_state_hat[11] := x_state[11] + (matL_Row11[10] * y_residual_error[10]) + (matL_Row11[11] * y_residual_error[11]) + (matL_Row11[12] * y_residual_error[12]);
x_state_hat[12] := x_state[12] + (matL_Row12[11] * y_residual_error[11]) + (matL_Row12[12] * y_residual_error[12]) + (matL_Row12[13] * y_residual_error[13]);
x_state_hat[13] := x_state[13] + (matL_Row13[12] * y_residual_error[12]) + (matL_Row13[13] * y_residual_error[13]) + (matL_Row13[14] * y_residual_error[14]);
x_state_hat[14] := x_state[14] + (matL_Row14[13] * y_residual_error[13]) + (matL_Row14[14] * y_residual_error[14]);

(* Step 5: Discrete State Propagation: x[k+1] = A*x_hat + B*u *)
x_state_next[1] := (matA_Row1[1] * x_state_hat[1]) + (matA_Row1[2] * x_state_hat[2]) + (matA_Row1[8] * x_state_hat[8]) + (matB_Row1[1] * u_control[1]) + (matB_Row1[8] * u_control[8]);
x_state_next[2] := (matA_Row2[1] * x_state_hat[1]) + (matA_Row2[2] * x_state_hat[2]) + (matA_Row2[3] * x_state_hat[3]) + (matA_Row2[9] * x_state_hat[9]) + (matB_Row2[2] * u_control[2]) + (matB_Row2[9] * u_control[9]);
x_state_next[3] := (matA_Row3[2] * x_state_hat[2]) + (matA_Row3[3] * x_state_hat[3]) + (matA_Row3[4] * x_state_hat[4]) + (matA_Row3[10] * x_state_hat[10]) + (matB_Row3[3] * u_control[3]) + (matB_Row3[10] * u_control[10]);
x_state_next[4] := (matA_Row4[3] * x_state_hat[3]) + (matA_Row4[4] * x_state_hat[4]) + (matA_Row4[5] * x_state_hat[5]) + (matA_Row4[11] * x_state_hat[11]) + (matB_Row4[4] * u_control[4]) + (matB_Row4[11] * u_control[11]);
x_state_next[5] := (matA_Row5[4] * x_state_hat[4]) + (matA_Row5[5] * x_state_hat[5]) + (matA_Row5[6] * x_state_hat[6]) + (matA_Row5[12] * x_state_hat[12]) + (matB_Row5[5] * u_control[5]) + (matB_Row5[12] * u_control[12]);
x_state_next[6] := (matA_Row6[5] * x_state_hat[5]) + (matA_Row6[6] * x_state_hat[6]) + (matA_Row6[7] * x_state_hat[7]) + (matA_Row6[13] * x_state_hat[13]) + (matB_Row6[6] * u_control[6]) + (matB_Row6[13] * u_control[13]);
x_state_next[7] := (matA_Row7[6] * x_state_hat[6]) + (matA_Row7[7] * x_state_hat[7]) + (matA_Row7[8] * x_state_hat[8]) + (matA_Row7[14] * x_state_hat[14]) + (matB_Row7[7] * u_control[7]) + (matB_Row7[14] * u_control[14]);
x_state_next[8] := (matA_Row8[1] * x_state_hat[1]) + (matA_Row8[7] * x_state_hat[7]) + (matA_Row8[8] * x_state_hat[8]) + (matA_Row8[9] * x_state_hat[9]) + (matB_Row8[1] * u_control[1]) + (matB_Row8[8] * u_control[8]);
x_state_next[9] := (matA_Row9[2] * x_state_hat[2]) + (matA_Row9[8] * x_state_hat[8]) + (matA_Row9[9] * x_state_hat[9]) + (matA_Row9[10] * x_state_hat[10]) + (matB_Row9[2] * u_control[2]) + (matB_Row9[9] * u_control[9]);
x_state_next[10] := (matA_Row10[3] * x_state_hat[3]) + (matA_Row10[9] * x_state_hat[9]) + (matA_Row10[10] * x_state_hat[10]) + (matA_Row10[11] * x_state_hat[11]) + (matB_Row10[3] * u_control[3]) + (matB_Row10[10] * u_control[10]);
x_state_next[11] := (matA_Row11[4] * x_state_hat[4]) + (matA_Row11[10] * x_state_hat[10]) + (matA_Row11[11] * x_state_hat[11]) + (matA_Row11[12] * x_state_hat[12]) + (matB_Row11[4] * u_control[4]) + (matB_Row11[11] * u_control[11]);
x_state_next[12] := (matA_Row12[5] * x_state_hat[5]) + (matA_Row12[11] * x_state_hat[11]) + (matA_Row12[12] * x_state_hat[12]) + (matA_Row12[13] * x_state_hat[13]) + (matB_Row12[5] * u_control[5]) + (matB_Row12[12] * u_control[12]);
x_state_next[13] := (matA_Row13[6] * x_state_hat[6]) + (matA_Row13[12] * x_state_hat[12]) + (matA_Row13[13] * x_state_hat[13]) + (matA_Row13[14] * x_state_hat[14]) + (matB_Row13[6] * u_control[6]) + (matB_Row13[13] * u_control[13]);
x_state_next[14] := (matA_Row14[7] * x_state_hat[7]) + (matA_Row14[13] * x_state_hat[13]) + (matA_Row14[14] * x_state_hat[14]) + (matB_Row14[7] * u_control[7]) + (matB_Row14[14] * u_control[14]);

(* Step 6: Commit Propagated States for Next Discrete Scan *)
x_state[1] := x_state_next[1];
x_state[2] := x_state_next[2];
x_state[3] := x_state_next[3];
x_state[4] := x_state_next[4];
x_state[5] := x_state_next[5];
x_state[6] := x_state_next[6];
x_state[7] := x_state_next[7];
x_state[8] := x_state_next[8];
x_state[9] := x_state_next[9];
x_state[10] := x_state_next[10];
x_state[11] := x_state_next[11];
x_state[12] := x_state_next[12];
x_state[13] := x_state_next[13];
x_state[14] := x_state_next[14];

(* Step 7: 7-Stand Tandem Mass Flow Continuity & Volumetric Delivery Rate *)
(* Stand F1 Strip Velocity [m/s] *)
fTempRealCalc1 := (fF1_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF1_WorkRollRadiusNominal / 60000.0) * (1.0 + fF1_ForwardSlipCoeff);
(* Stand F2 Strip Velocity [m/s] *)
fTempRealCalc1 := (fF2_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF2_WorkRollRadiusNominal / 60000.0) * (1.0 + fF2_ForwardSlipCoeff);
(* Stand F3 Strip Velocity [m/s] *)
fTempRealCalc1 := (fF3_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF3_WorkRollRadiusNominal / 60000.0) * (1.0 + fF3_ForwardSlipCoeff);
(* Stand F4 Strip Velocity [m/s] *)
fTempRealCalc1 := (fF4_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF4_WorkRollRadiusNominal / 60000.0) * (1.0 + fF4_ForwardSlipCoeff);
(* Stand F5 Strip Velocity [m/s] *)
fTempRealCalc2 := (fF5_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF5_WorkRollRadiusNominal / 60000.0) * (1.0 + fF5_ForwardSlipCoeff);
(* Stand F6 Strip Velocity [m/s] *)
fTempRealCalc2 := (fF6_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF6_WorkRollRadiusNominal / 60000.0) * (1.0 + fF6_ForwardSlipCoeff);
(* Stand F7 Strip Velocity [m/s] *)
fTempRealCalc2 := (fF7_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF7_WorkRollRadiusNominal / 60000.0) * (1.0 + fF7_ForwardSlipCoeff);
fExitMassFlowRate_m3s := (fTempRealCalc2 * fF7_CalculatedExitThick_h * 0.001 * fRefExitWidth * 0.001);
fMassFlowBalanceDiscrepancy := ABS((fTempRealCalc1 * fF1_CalculatedExitThick_h) - (fTempRealCalc2 * fF7_CalculatedExitThick_h)) * 0.001 * (fRefExitWidth * 0.001);
(* =================================================================================================== *)
(* PHASE 6: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PROJECTED GRADIENT DESCENT (PGD)           *)
(* Objective: Min J = (1/2)*x'Qx + (1/2)*du'Rdu + (1/2)*x'Px subject to Box & Slew Rate Constraints    *)
(* =================================================================================================== *)

(* Initialize MPC Optimization Solver State *)
fMPC_BestCost := 1.0E9;
nMPC_IterationsExecuted := 0;
u_mpc_candidate[1] := u_control[1];
u_mpc_candidate[2] := u_control[2];
u_mpc_candidate[3] := u_control[3];
u_mpc_candidate[4] := u_control[4];
u_mpc_candidate[5] := u_control[5];
u_mpc_candidate[6] := u_control[6];
u_mpc_candidate[7] := u_control[7];
u_mpc_candidate[8] := u_control[8];
u_mpc_candidate[9] := u_control[9];
u_mpc_candidate[10] := u_control[10];
u_mpc_candidate[11] := u_control[11];
u_mpc_candidate[12] := u_control[12];
u_mpc_candidate[13] := u_control[13];
u_mpc_candidate[14] := u_control[14];

(* --------------------------------------------------------------------------------------------------- *)
(* UNROLLED PGD ITERATION #1                                                                        *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Evaluate Objective Gradient Vector grad_J *)
grad_J_cost[1] := (diag_Q_StateWeight[1] * x_state[1] * 0.01) + (diag_R_ActuatorSlewWeight[1] * (u_mpc_candidate[1] - u_control_prev[1]));
grad_J_cost[2] := (diag_Q_StateWeight[2] * x_state[2] * 0.01) + (diag_R_ActuatorSlewWeight[2] * (u_mpc_candidate[2] - u_control_prev[2]));
grad_J_cost[3] := (diag_Q_StateWeight[3] * x_state[3] * 0.01) + (diag_R_ActuatorSlewWeight[3] * (u_mpc_candidate[3] - u_control_prev[3]));
grad_J_cost[4] := (diag_Q_StateWeight[4] * x_state[4] * 0.01) + (diag_R_ActuatorSlewWeight[4] * (u_mpc_candidate[4] - u_control_prev[4]));
grad_J_cost[5] := (diag_Q_StateWeight[5] * x_state[5] * 0.01) + (diag_R_ActuatorSlewWeight[5] * (u_mpc_candidate[5] - u_control_prev[5]));
grad_J_cost[6] := (diag_Q_StateWeight[6] * x_state[6] * 0.01) + (diag_R_ActuatorSlewWeight[6] * (u_mpc_candidate[6] - u_control_prev[6]));
grad_J_cost[7] := (diag_Q_StateWeight[7] * x_state[7] * 0.01) + (diag_R_ActuatorSlewWeight[7] * (u_mpc_candidate[7] - u_control_prev[7]));
grad_J_cost[8] := (diag_Q_StateWeight[8] * x_state[8] * 0.01) + (diag_R_ActuatorSlewWeight[8] * (u_mpc_candidate[8] - u_control_prev[8]));
grad_J_cost[9] := (diag_Q_StateWeight[9] * x_state[9] * 0.01) + (diag_R_ActuatorSlewWeight[9] * (u_mpc_candidate[9] - u_control_prev[9]));
grad_J_cost[10] := (diag_Q_StateWeight[10] * x_state[10] * 0.01) + (diag_R_ActuatorSlewWeight[10] * (u_mpc_candidate[10] - u_control_prev[10]));
grad_J_cost[11] := (diag_Q_StateWeight[11] * x_state[11] * 0.01) + (diag_R_ActuatorSlewWeight[11] * (u_mpc_candidate[11] - u_control_prev[11]));
grad_J_cost[12] := (diag_Q_StateWeight[12] * x_state[12] * 0.01) + (diag_R_ActuatorSlewWeight[12] * (u_mpc_candidate[12] - u_control_prev[12]));
grad_J_cost[13] := (diag_Q_StateWeight[13] * x_state[13] * 0.01) + (diag_R_ActuatorSlewWeight[13] * (u_mpc_candidate[13] - u_control_prev[13]));
grad_J_cost[14] := (diag_Q_StateWeight[14] * x_state[14] * 0.01) + (diag_R_ActuatorSlewWeight[14] * (u_mpc_candidate[14] - u_control_prev[14]));

(* Step 1.2: Gradient Descent Step, Box Limit & Slew Rate Projection *)
fTempRealCalc1 := u_mpc_candidate[1] - (fMPC_StepSize_alpha * grad_J_cost[1]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[1], fTempRealCalc1, u_upper_box_limit[1]);
u_mpc_candidate[1] := LIMIT(u_control_prev[1] - delta_u_slew_max[1], fTempRealCalc2, u_control_prev[1] + delta_u_slew_max[1]);
fTempRealCalc1 := u_mpc_candidate[2] - (fMPC_StepSize_alpha * grad_J_cost[2]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[2], fTempRealCalc1, u_upper_box_limit[2]);
u_mpc_candidate[2] := LIMIT(u_control_prev[2] - delta_u_slew_max[2], fTempRealCalc2, u_control_prev[2] + delta_u_slew_max[2]);
fTempRealCalc1 := u_mpc_candidate[3] - (fMPC_StepSize_alpha * grad_J_cost[3]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[3], fTempRealCalc1, u_upper_box_limit[3]);
u_mpc_candidate[3] := LIMIT(u_control_prev[3] - delta_u_slew_max[3], fTempRealCalc2, u_control_prev[3] + delta_u_slew_max[3]);
fTempRealCalc1 := u_mpc_candidate[4] - (fMPC_StepSize_alpha * grad_J_cost[4]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[4], fTempRealCalc1, u_upper_box_limit[4]);
u_mpc_candidate[4] := LIMIT(u_control_prev[4] - delta_u_slew_max[4], fTempRealCalc2, u_control_prev[4] + delta_u_slew_max[4]);
fTempRealCalc1 := u_mpc_candidate[5] - (fMPC_StepSize_alpha * grad_J_cost[5]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[5], fTempRealCalc1, u_upper_box_limit[5]);
u_mpc_candidate[5] := LIMIT(u_control_prev[5] - delta_u_slew_max[5], fTempRealCalc2, u_control_prev[5] + delta_u_slew_max[5]);
fTempRealCalc1 := u_mpc_candidate[6] - (fMPC_StepSize_alpha * grad_J_cost[6]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[6], fTempRealCalc1, u_upper_box_limit[6]);
u_mpc_candidate[6] := LIMIT(u_control_prev[6] - delta_u_slew_max[6], fTempRealCalc2, u_control_prev[6] + delta_u_slew_max[6]);
fTempRealCalc1 := u_mpc_candidate[7] - (fMPC_StepSize_alpha * grad_J_cost[7]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[7], fTempRealCalc1, u_upper_box_limit[7]);
u_mpc_candidate[7] := LIMIT(u_control_prev[7] - delta_u_slew_max[7], fTempRealCalc2, u_control_prev[7] + delta_u_slew_max[7]);
fTempRealCalc1 := u_mpc_candidate[8] - (fMPC_StepSize_alpha * grad_J_cost[8]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[8], fTempRealCalc1, u_upper_box_limit[8]);
u_mpc_candidate[8] := LIMIT(u_control_prev[8] - delta_u_slew_max[8], fTempRealCalc2, u_control_prev[8] + delta_u_slew_max[8]);
fTempRealCalc1 := u_mpc_candidate[9] - (fMPC_StepSize_alpha * grad_J_cost[9]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[9], fTempRealCalc1, u_upper_box_limit[9]);
u_mpc_candidate[9] := LIMIT(u_control_prev[9] - delta_u_slew_max[9], fTempRealCalc2, u_control_prev[9] + delta_u_slew_max[9]);
fTempRealCalc1 := u_mpc_candidate[10] - (fMPC_StepSize_alpha * grad_J_cost[10]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[10], fTempRealCalc1, u_upper_box_limit[10]);
u_mpc_candidate[10] := LIMIT(u_control_prev[10] - delta_u_slew_max[10], fTempRealCalc2, u_control_prev[10] + delta_u_slew_max[10]);
fTempRealCalc1 := u_mpc_candidate[11] - (fMPC_StepSize_alpha * grad_J_cost[11]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[11], fTempRealCalc1, u_upper_box_limit[11]);
u_mpc_candidate[11] := LIMIT(u_control_prev[11] - delta_u_slew_max[11], fTempRealCalc2, u_control_prev[11] + delta_u_slew_max[11]);
fTempRealCalc1 := u_mpc_candidate[12] - (fMPC_StepSize_alpha * grad_J_cost[12]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[12], fTempRealCalc1, u_upper_box_limit[12]);
u_mpc_candidate[12] := LIMIT(u_control_prev[12] - delta_u_slew_max[12], fTempRealCalc2, u_control_prev[12] + delta_u_slew_max[12]);
fTempRealCalc1 := u_mpc_candidate[13] - (fMPC_StepSize_alpha * grad_J_cost[13]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[13], fTempRealCalc1, u_upper_box_limit[13]);
u_mpc_candidate[13] := LIMIT(u_control_prev[13] - delta_u_slew_max[13], fTempRealCalc2, u_control_prev[13] + delta_u_slew_max[13]);
fTempRealCalc1 := u_mpc_candidate[14] - (fMPC_StepSize_alpha * grad_J_cost[14]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[14], fTempRealCalc1, u_upper_box_limit[14]);
u_mpc_candidate[14] := LIMIT(u_control_prev[14] - delta_u_slew_max[14], fTempRealCalc2, u_control_prev[14] + delta_u_slew_max[14]);

(* Step 1.3: Compute Quadratic Tracking Cost J *)
fMPC_CurrentCost := 0.0;
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[1] * x_state[1] * x_state[1] * 0.005) + (diag_R_ActuatorSlewWeight[1] * EXPT(u_mpc_candidate[1] - u_control_prev[1], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[2] * x_state[2] * x_state[2] * 0.005) + (diag_R_ActuatorSlewWeight[2] * EXPT(u_mpc_candidate[2] - u_control_prev[2], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[3] * x_state[3] * x_state[3] * 0.005) + (diag_R_ActuatorSlewWeight[3] * EXPT(u_mpc_candidate[3] - u_control_prev[3], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[4] * x_state[4] * x_state[4] * 0.005) + (diag_R_ActuatorSlewWeight[4] * EXPT(u_mpc_candidate[4] - u_control_prev[4], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[5] * x_state[5] * x_state[5] * 0.005) + (diag_R_ActuatorSlewWeight[5] * EXPT(u_mpc_candidate[5] - u_control_prev[5], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[6] * x_state[6] * x_state[6] * 0.005) + (diag_R_ActuatorSlewWeight[6] * EXPT(u_mpc_candidate[6] - u_control_prev[6], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[7] * x_state[7] * x_state[7] * 0.005) + (diag_R_ActuatorSlewWeight[7] * EXPT(u_mpc_candidate[7] - u_control_prev[7], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[8] * x_state[8] * x_state[8] * 0.005) + (diag_R_ActuatorSlewWeight[8] * EXPT(u_mpc_candidate[8] - u_control_prev[8], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[9] * x_state[9] * x_state[9] * 0.005) + (diag_R_ActuatorSlewWeight[9] * EXPT(u_mpc_candidate[9] - u_control_prev[9], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[10] * x_state[10] * x_state[10] * 0.005) + (diag_R_ActuatorSlewWeight[10] * EXPT(u_mpc_candidate[10] - u_control_prev[10], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[11] * x_state[11] * x_state[11] * 0.005) + (diag_R_ActuatorSlewWeight[11] * EXPT(u_mpc_candidate[11] - u_control_prev[11], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[12] * x_state[12] * x_state[12] * 0.005) + (diag_R_ActuatorSlewWeight[12] * EXPT(u_mpc_candidate[12] - u_control_prev[12], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[13] * x_state[13] * x_state[13] * 0.005) + (diag_R_ActuatorSlewWeight[13] * EXPT(u_mpc_candidate[13] - u_control_prev[13], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[14] * x_state[14] * x_state[14] * 0.005) + (diag_R_ActuatorSlewWeight[14] * EXPT(u_mpc_candidate[14] - u_control_prev[14], 2.0) * 0.5);
IF fMPC_CurrentCost < fMPC_BestCost THEN
    fMPC_BestCost := fMPC_CurrentCost;
END_IF;
nMPC_IterationsExecuted := nMPC_IterationsExecuted + 1;

(* --------------------------------------------------------------------------------------------------- *)
(* UNROLLED PGD ITERATION #2                                                                        *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 2.1: Evaluate Objective Gradient Vector grad_J *)
grad_J_cost[1] := (diag_Q_StateWeight[1] * x_state[1] * 0.01) + (diag_R_ActuatorSlewWeight[1] * (u_mpc_candidate[1] - u_control_prev[1]));
grad_J_cost[2] := (diag_Q_StateWeight[2] * x_state[2] * 0.01) + (diag_R_ActuatorSlewWeight[2] * (u_mpc_candidate[2] - u_control_prev[2]));
grad_J_cost[3] := (diag_Q_StateWeight[3] * x_state[3] * 0.01) + (diag_R_ActuatorSlewWeight[3] * (u_mpc_candidate[3] - u_control_prev[3]));
grad_J_cost[4] := (diag_Q_StateWeight[4] * x_state[4] * 0.01) + (diag_R_ActuatorSlewWeight[4] * (u_mpc_candidate[4] - u_control_prev[4]));
grad_J_cost[5] := (diag_Q_StateWeight[5] * x_state[5] * 0.01) + (diag_R_ActuatorSlewWeight[5] * (u_mpc_candidate[5] - u_control_prev[5]));
grad_J_cost[6] := (diag_Q_StateWeight[6] * x_state[6] * 0.01) + (diag_R_ActuatorSlewWeight[6] * (u_mpc_candidate[6] - u_control_prev[6]));
grad_J_cost[7] := (diag_Q_StateWeight[7] * x_state[7] * 0.01) + (diag_R_ActuatorSlewWeight[7] * (u_mpc_candidate[7] - u_control_prev[7]));
grad_J_cost[8] := (diag_Q_StateWeight[8] * x_state[8] * 0.01) + (diag_R_ActuatorSlewWeight[8] * (u_mpc_candidate[8] - u_control_prev[8]));
grad_J_cost[9] := (diag_Q_StateWeight[9] * x_state[9] * 0.01) + (diag_R_ActuatorSlewWeight[9] * (u_mpc_candidate[9] - u_control_prev[9]));
grad_J_cost[10] := (diag_Q_StateWeight[10] * x_state[10] * 0.01) + (diag_R_ActuatorSlewWeight[10] * (u_mpc_candidate[10] - u_control_prev[10]));
grad_J_cost[11] := (diag_Q_StateWeight[11] * x_state[11] * 0.01) + (diag_R_ActuatorSlewWeight[11] * (u_mpc_candidate[11] - u_control_prev[11]));
grad_J_cost[12] := (diag_Q_StateWeight[12] * x_state[12] * 0.01) + (diag_R_ActuatorSlewWeight[12] * (u_mpc_candidate[12] - u_control_prev[12]));
grad_J_cost[13] := (diag_Q_StateWeight[13] * x_state[13] * 0.01) + (diag_R_ActuatorSlewWeight[13] * (u_mpc_candidate[13] - u_control_prev[13]));
grad_J_cost[14] := (diag_Q_StateWeight[14] * x_state[14] * 0.01) + (diag_R_ActuatorSlewWeight[14] * (u_mpc_candidate[14] - u_control_prev[14]));

(* Step 2.2: Gradient Descent Step, Box Limit & Slew Rate Projection *)
fTempRealCalc1 := u_mpc_candidate[1] - (fMPC_StepSize_alpha * grad_J_cost[1]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[1], fTempRealCalc1, u_upper_box_limit[1]);
u_mpc_candidate[1] := LIMIT(u_control_prev[1] - delta_u_slew_max[1], fTempRealCalc2, u_control_prev[1] + delta_u_slew_max[1]);
fTempRealCalc1 := u_mpc_candidate[2] - (fMPC_StepSize_alpha * grad_J_cost[2]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[2], fTempRealCalc1, u_upper_box_limit[2]);
u_mpc_candidate[2] := LIMIT(u_control_prev[2] - delta_u_slew_max[2], fTempRealCalc2, u_control_prev[2] + delta_u_slew_max[2]);
fTempRealCalc1 := u_mpc_candidate[3] - (fMPC_StepSize_alpha * grad_J_cost[3]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[3], fTempRealCalc1, u_upper_box_limit[3]);
u_mpc_candidate[3] := LIMIT(u_control_prev[3] - delta_u_slew_max[3], fTempRealCalc2, u_control_prev[3] + delta_u_slew_max[3]);
fTempRealCalc1 := u_mpc_candidate[4] - (fMPC_StepSize_alpha * grad_J_cost[4]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[4], fTempRealCalc1, u_upper_box_limit[4]);
u_mpc_candidate[4] := LIMIT(u_control_prev[4] - delta_u_slew_max[4], fTempRealCalc2, u_control_prev[4] + delta_u_slew_max[4]);
fTempRealCalc1 := u_mpc_candidate[5] - (fMPC_StepSize_alpha * grad_J_cost[5]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[5], fTempRealCalc1, u_upper_box_limit[5]);
u_mpc_candidate[5] := LIMIT(u_control_prev[5] - delta_u_slew_max[5], fTempRealCalc2, u_control_prev[5] + delta_u_slew_max[5]);
fTempRealCalc1 := u_mpc_candidate[6] - (fMPC_StepSize_alpha * grad_J_cost[6]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[6], fTempRealCalc1, u_upper_box_limit[6]);
u_mpc_candidate[6] := LIMIT(u_control_prev[6] - delta_u_slew_max[6], fTempRealCalc2, u_control_prev[6] + delta_u_slew_max[6]);
fTempRealCalc1 := u_mpc_candidate[7] - (fMPC_StepSize_alpha * grad_J_cost[7]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[7], fTempRealCalc1, u_upper_box_limit[7]);
u_mpc_candidate[7] := LIMIT(u_control_prev[7] - delta_u_slew_max[7], fTempRealCalc2, u_control_prev[7] + delta_u_slew_max[7]);
fTempRealCalc1 := u_mpc_candidate[8] - (fMPC_StepSize_alpha * grad_J_cost[8]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[8], fTempRealCalc1, u_upper_box_limit[8]);
u_mpc_candidate[8] := LIMIT(u_control_prev[8] - delta_u_slew_max[8], fTempRealCalc2, u_control_prev[8] + delta_u_slew_max[8]);
fTempRealCalc1 := u_mpc_candidate[9] - (fMPC_StepSize_alpha * grad_J_cost[9]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[9], fTempRealCalc1, u_upper_box_limit[9]);
u_mpc_candidate[9] := LIMIT(u_control_prev[9] - delta_u_slew_max[9], fTempRealCalc2, u_control_prev[9] + delta_u_slew_max[9]);
fTempRealCalc1 := u_mpc_candidate[10] - (fMPC_StepSize_alpha * grad_J_cost[10]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[10], fTempRealCalc1, u_upper_box_limit[10]);
u_mpc_candidate[10] := LIMIT(u_control_prev[10] - delta_u_slew_max[10], fTempRealCalc2, u_control_prev[10] + delta_u_slew_max[10]);
fTempRealCalc1 := u_mpc_candidate[11] - (fMPC_StepSize_alpha * grad_J_cost[11]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[11], fTempRealCalc1, u_upper_box_limit[11]);
u_mpc_candidate[11] := LIMIT(u_control_prev[11] - delta_u_slew_max[11], fTempRealCalc2, u_control_prev[11] + delta_u_slew_max[11]);
fTempRealCalc1 := u_mpc_candidate[12] - (fMPC_StepSize_alpha * grad_J_cost[12]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[12], fTempRealCalc1, u_upper_box_limit[12]);
u_mpc_candidate[12] := LIMIT(u_control_prev[12] - delta_u_slew_max[12], fTempRealCalc2, u_control_prev[12] + delta_u_slew_max[12]);
fTempRealCalc1 := u_mpc_candidate[13] - (fMPC_StepSize_alpha * grad_J_cost[13]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[13], fTempRealCalc1, u_upper_box_limit[13]);
u_mpc_candidate[13] := LIMIT(u_control_prev[13] - delta_u_slew_max[13], fTempRealCalc2, u_control_prev[13] + delta_u_slew_max[13]);
fTempRealCalc1 := u_mpc_candidate[14] - (fMPC_StepSize_alpha * grad_J_cost[14]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[14], fTempRealCalc1, u_upper_box_limit[14]);
u_mpc_candidate[14] := LIMIT(u_control_prev[14] - delta_u_slew_max[14], fTempRealCalc2, u_control_prev[14] + delta_u_slew_max[14]);

(* Step 2.3: Compute Quadratic Tracking Cost J *)
fMPC_CurrentCost := 0.0;
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[1] * x_state[1] * x_state[1] * 0.005) + (diag_R_ActuatorSlewWeight[1] * EXPT(u_mpc_candidate[1] - u_control_prev[1], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[2] * x_state[2] * x_state[2] * 0.005) + (diag_R_ActuatorSlewWeight[2] * EXPT(u_mpc_candidate[2] - u_control_prev[2], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[3] * x_state[3] * x_state[3] * 0.005) + (diag_R_ActuatorSlewWeight[3] * EXPT(u_mpc_candidate[3] - u_control_prev[3], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[4] * x_state[4] * x_state[4] * 0.005) + (diag_R_ActuatorSlewWeight[4] * EXPT(u_mpc_candidate[4] - u_control_prev[4], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[5] * x_state[5] * x_state[5] * 0.005) + (diag_R_ActuatorSlewWeight[5] * EXPT(u_mpc_candidate[5] - u_control_prev[5], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[6] * x_state[6] * x_state[6] * 0.005) + (diag_R_ActuatorSlewWeight[6] * EXPT(u_mpc_candidate[6] - u_control_prev[6], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[7] * x_state[7] * x_state[7] * 0.005) + (diag_R_ActuatorSlewWeight[7] * EXPT(u_mpc_candidate[7] - u_control_prev[7], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[8] * x_state[8] * x_state[8] * 0.005) + (diag_R_ActuatorSlewWeight[8] * EXPT(u_mpc_candidate[8] - u_control_prev[8], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[9] * x_state[9] * x_state[9] * 0.005) + (diag_R_ActuatorSlewWeight[9] * EXPT(u_mpc_candidate[9] - u_control_prev[9], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[10] * x_state[10] * x_state[10] * 0.005) + (diag_R_ActuatorSlewWeight[10] * EXPT(u_mpc_candidate[10] - u_control_prev[10], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[11] * x_state[11] * x_state[11] * 0.005) + (diag_R_ActuatorSlewWeight[11] * EXPT(u_mpc_candidate[11] - u_control_prev[11], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[12] * x_state[12] * x_state[12] * 0.005) + (diag_R_ActuatorSlewWeight[12] * EXPT(u_mpc_candidate[12] - u_control_prev[12], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[13] * x_state[13] * x_state[13] * 0.005) + (diag_R_ActuatorSlewWeight[13] * EXPT(u_mpc_candidate[13] - u_control_prev[13], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[14] * x_state[14] * x_state[14] * 0.005) + (diag_R_ActuatorSlewWeight[14] * EXPT(u_mpc_candidate[14] - u_control_prev[14], 2.0) * 0.5);
IF fMPC_CurrentCost < fMPC_BestCost THEN
    fMPC_BestCost := fMPC_CurrentCost;
END_IF;
nMPC_IterationsExecuted := nMPC_IterationsExecuted + 1;

(* --------------------------------------------------------------------------------------------------- *)
(* UNROLLED PGD ITERATION #3                                                                        *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 3.1: Evaluate Objective Gradient Vector grad_J *)
grad_J_cost[1] := (diag_Q_StateWeight[1] * x_state[1] * 0.01) + (diag_R_ActuatorSlewWeight[1] * (u_mpc_candidate[1] - u_control_prev[1]));
grad_J_cost[2] := (diag_Q_StateWeight[2] * x_state[2] * 0.01) + (diag_R_ActuatorSlewWeight[2] * (u_mpc_candidate[2] - u_control_prev[2]));
grad_J_cost[3] := (diag_Q_StateWeight[3] * x_state[3] * 0.01) + (diag_R_ActuatorSlewWeight[3] * (u_mpc_candidate[3] - u_control_prev[3]));
grad_J_cost[4] := (diag_Q_StateWeight[4] * x_state[4] * 0.01) + (diag_R_ActuatorSlewWeight[4] * (u_mpc_candidate[4] - u_control_prev[4]));
grad_J_cost[5] := (diag_Q_StateWeight[5] * x_state[5] * 0.01) + (diag_R_ActuatorSlewWeight[5] * (u_mpc_candidate[5] - u_control_prev[5]));
grad_J_cost[6] := (diag_Q_StateWeight[6] * x_state[6] * 0.01) + (diag_R_ActuatorSlewWeight[6] * (u_mpc_candidate[6] - u_control_prev[6]));
grad_J_cost[7] := (diag_Q_StateWeight[7] * x_state[7] * 0.01) + (diag_R_ActuatorSlewWeight[7] * (u_mpc_candidate[7] - u_control_prev[7]));
grad_J_cost[8] := (diag_Q_StateWeight[8] * x_state[8] * 0.01) + (diag_R_ActuatorSlewWeight[8] * (u_mpc_candidate[8] - u_control_prev[8]));
grad_J_cost[9] := (diag_Q_StateWeight[9] * x_state[9] * 0.01) + (diag_R_ActuatorSlewWeight[9] * (u_mpc_candidate[9] - u_control_prev[9]));
grad_J_cost[10] := (diag_Q_StateWeight[10] * x_state[10] * 0.01) + (diag_R_ActuatorSlewWeight[10] * (u_mpc_candidate[10] - u_control_prev[10]));
grad_J_cost[11] := (diag_Q_StateWeight[11] * x_state[11] * 0.01) + (diag_R_ActuatorSlewWeight[11] * (u_mpc_candidate[11] - u_control_prev[11]));
grad_J_cost[12] := (diag_Q_StateWeight[12] * x_state[12] * 0.01) + (diag_R_ActuatorSlewWeight[12] * (u_mpc_candidate[12] - u_control_prev[12]));
grad_J_cost[13] := (diag_Q_StateWeight[13] * x_state[13] * 0.01) + (diag_R_ActuatorSlewWeight[13] * (u_mpc_candidate[13] - u_control_prev[13]));
grad_J_cost[14] := (diag_Q_StateWeight[14] * x_state[14] * 0.01) + (diag_R_ActuatorSlewWeight[14] * (u_mpc_candidate[14] - u_control_prev[14]));

(* Step 3.2: Gradient Descent Step, Box Limit & Slew Rate Projection *)
fTempRealCalc1 := u_mpc_candidate[1] - (fMPC_StepSize_alpha * grad_J_cost[1]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[1], fTempRealCalc1, u_upper_box_limit[1]);
u_mpc_candidate[1] := LIMIT(u_control_prev[1] - delta_u_slew_max[1], fTempRealCalc2, u_control_prev[1] + delta_u_slew_max[1]);
fTempRealCalc1 := u_mpc_candidate[2] - (fMPC_StepSize_alpha * grad_J_cost[2]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[2], fTempRealCalc1, u_upper_box_limit[2]);
u_mpc_candidate[2] := LIMIT(u_control_prev[2] - delta_u_slew_max[2], fTempRealCalc2, u_control_prev[2] + delta_u_slew_max[2]);
fTempRealCalc1 := u_mpc_candidate[3] - (fMPC_StepSize_alpha * grad_J_cost[3]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[3], fTempRealCalc1, u_upper_box_limit[3]);
u_mpc_candidate[3] := LIMIT(u_control_prev[3] - delta_u_slew_max[3], fTempRealCalc2, u_control_prev[3] + delta_u_slew_max[3]);
fTempRealCalc1 := u_mpc_candidate[4] - (fMPC_StepSize_alpha * grad_J_cost[4]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[4], fTempRealCalc1, u_upper_box_limit[4]);
u_mpc_candidate[4] := LIMIT(u_control_prev[4] - delta_u_slew_max[4], fTempRealCalc2, u_control_prev[4] + delta_u_slew_max[4]);
fTempRealCalc1 := u_mpc_candidate[5] - (fMPC_StepSize_alpha * grad_J_cost[5]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[5], fTempRealCalc1, u_upper_box_limit[5]);
u_mpc_candidate[5] := LIMIT(u_control_prev[5] - delta_u_slew_max[5], fTempRealCalc2, u_control_prev[5] + delta_u_slew_max[5]);
fTempRealCalc1 := u_mpc_candidate[6] - (fMPC_StepSize_alpha * grad_J_cost[6]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[6], fTempRealCalc1, u_upper_box_limit[6]);
u_mpc_candidate[6] := LIMIT(u_control_prev[6] - delta_u_slew_max[6], fTempRealCalc2, u_control_prev[6] + delta_u_slew_max[6]);
fTempRealCalc1 := u_mpc_candidate[7] - (fMPC_StepSize_alpha * grad_J_cost[7]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[7], fTempRealCalc1, u_upper_box_limit[7]);
u_mpc_candidate[7] := LIMIT(u_control_prev[7] - delta_u_slew_max[7], fTempRealCalc2, u_control_prev[7] + delta_u_slew_max[7]);
fTempRealCalc1 := u_mpc_candidate[8] - (fMPC_StepSize_alpha * grad_J_cost[8]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[8], fTempRealCalc1, u_upper_box_limit[8]);
u_mpc_candidate[8] := LIMIT(u_control_prev[8] - delta_u_slew_max[8], fTempRealCalc2, u_control_prev[8] + delta_u_slew_max[8]);
fTempRealCalc1 := u_mpc_candidate[9] - (fMPC_StepSize_alpha * grad_J_cost[9]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[9], fTempRealCalc1, u_upper_box_limit[9]);
u_mpc_candidate[9] := LIMIT(u_control_prev[9] - delta_u_slew_max[9], fTempRealCalc2, u_control_prev[9] + delta_u_slew_max[9]);
fTempRealCalc1 := u_mpc_candidate[10] - (fMPC_StepSize_alpha * grad_J_cost[10]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[10], fTempRealCalc1, u_upper_box_limit[10]);
u_mpc_candidate[10] := LIMIT(u_control_prev[10] - delta_u_slew_max[10], fTempRealCalc2, u_control_prev[10] + delta_u_slew_max[10]);
fTempRealCalc1 := u_mpc_candidate[11] - (fMPC_StepSize_alpha * grad_J_cost[11]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[11], fTempRealCalc1, u_upper_box_limit[11]);
u_mpc_candidate[11] := LIMIT(u_control_prev[11] - delta_u_slew_max[11], fTempRealCalc2, u_control_prev[11] + delta_u_slew_max[11]);
fTempRealCalc1 := u_mpc_candidate[12] - (fMPC_StepSize_alpha * grad_J_cost[12]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[12], fTempRealCalc1, u_upper_box_limit[12]);
u_mpc_candidate[12] := LIMIT(u_control_prev[12] - delta_u_slew_max[12], fTempRealCalc2, u_control_prev[12] + delta_u_slew_max[12]);
fTempRealCalc1 := u_mpc_candidate[13] - (fMPC_StepSize_alpha * grad_J_cost[13]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[13], fTempRealCalc1, u_upper_box_limit[13]);
u_mpc_candidate[13] := LIMIT(u_control_prev[13] - delta_u_slew_max[13], fTempRealCalc2, u_control_prev[13] + delta_u_slew_max[13]);
fTempRealCalc1 := u_mpc_candidate[14] - (fMPC_StepSize_alpha * grad_J_cost[14]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[14], fTempRealCalc1, u_upper_box_limit[14]);
u_mpc_candidate[14] := LIMIT(u_control_prev[14] - delta_u_slew_max[14], fTempRealCalc2, u_control_prev[14] + delta_u_slew_max[14]);

(* Step 3.3: Compute Quadratic Tracking Cost J *)
fMPC_CurrentCost := 0.0;
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[1] * x_state[1] * x_state[1] * 0.005) + (diag_R_ActuatorSlewWeight[1] * EXPT(u_mpc_candidate[1] - u_control_prev[1], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[2] * x_state[2] * x_state[2] * 0.005) + (diag_R_ActuatorSlewWeight[2] * EXPT(u_mpc_candidate[2] - u_control_prev[2], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[3] * x_state[3] * x_state[3] * 0.005) + (diag_R_ActuatorSlewWeight[3] * EXPT(u_mpc_candidate[3] - u_control_prev[3], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[4] * x_state[4] * x_state[4] * 0.005) + (diag_R_ActuatorSlewWeight[4] * EXPT(u_mpc_candidate[4] - u_control_prev[4], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[5] * x_state[5] * x_state[5] * 0.005) + (diag_R_ActuatorSlewWeight[5] * EXPT(u_mpc_candidate[5] - u_control_prev[5], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[6] * x_state[6] * x_state[6] * 0.005) + (diag_R_ActuatorSlewWeight[6] * EXPT(u_mpc_candidate[6] - u_control_prev[6], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[7] * x_state[7] * x_state[7] * 0.005) + (diag_R_ActuatorSlewWeight[7] * EXPT(u_mpc_candidate[7] - u_control_prev[7], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[8] * x_state[8] * x_state[8] * 0.005) + (diag_R_ActuatorSlewWeight[8] * EXPT(u_mpc_candidate[8] - u_control_prev[8], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[9] * x_state[9] * x_state[9] * 0.005) + (diag_R_ActuatorSlewWeight[9] * EXPT(u_mpc_candidate[9] - u_control_prev[9], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[10] * x_state[10] * x_state[10] * 0.005) + (diag_R_ActuatorSlewWeight[10] * EXPT(u_mpc_candidate[10] - u_control_prev[10], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[11] * x_state[11] * x_state[11] * 0.005) + (diag_R_ActuatorSlewWeight[11] * EXPT(u_mpc_candidate[11] - u_control_prev[11], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[12] * x_state[12] * x_state[12] * 0.005) + (diag_R_ActuatorSlewWeight[12] * EXPT(u_mpc_candidate[12] - u_control_prev[12], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[13] * x_state[13] * x_state[13] * 0.005) + (diag_R_ActuatorSlewWeight[13] * EXPT(u_mpc_candidate[13] - u_control_prev[13], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[14] * x_state[14] * x_state[14] * 0.005) + (diag_R_ActuatorSlewWeight[14] * EXPT(u_mpc_candidate[14] - u_control_prev[14], 2.0) * 0.5);
IF fMPC_CurrentCost < fMPC_BestCost THEN
    fMPC_BestCost := fMPC_CurrentCost;
END_IF;
nMPC_IterationsExecuted := nMPC_IterationsExecuted + 1;

(* Step 4: Inject Optimal MPC Control Trajectories into Stand Gap Setpoints *)
fF1_CmdRollGapPosition_DS := fF1_DatumZeroGap_S0 + u_mpc_candidate[1];
fF1_CmdRollGapPosition_OS := fF1_DatumZeroGap_S0 + u_mpc_candidate[1];
fF2_CmdRollGapPosition_DS := fF2_DatumZeroGap_S0 + u_mpc_candidate[2];
fF2_CmdRollGapPosition_OS := fF2_DatumZeroGap_S0 + u_mpc_candidate[2];
fF3_CmdRollGapPosition_DS := fF3_DatumZeroGap_S0 + u_mpc_candidate[3];
fF3_CmdRollGapPosition_OS := fF3_DatumZeroGap_S0 + u_mpc_candidate[3];
fF4_CmdRollGapPosition_DS := fF4_DatumZeroGap_S0 + u_mpc_candidate[4];
fF4_CmdRollGapPosition_OS := fF4_DatumZeroGap_S0 + u_mpc_candidate[4];
fF5_CmdRollGapPosition_DS := fF5_DatumZeroGap_S0 + u_mpc_candidate[5];
fF5_CmdRollGapPosition_OS := fF5_DatumZeroGap_S0 + u_mpc_candidate[5];
fF6_CmdRollGapPosition_DS := fF6_DatumZeroGap_S0 + u_mpc_candidate[6];
fF6_CmdRollGapPosition_OS := fF6_DatumZeroGap_S0 + u_mpc_candidate[6];
fF7_CmdRollGapPosition_DS := fF7_DatumZeroGap_S0 + u_mpc_candidate[7];
fF7_CmdRollGapPosition_OS := fF7_DatumZeroGap_S0 + u_mpc_candidate[7];

(* Step 5: Store Control Vector for Prior-Cycle Delta Slew Calculations *)
u_control_prev[1] := u_mpc_candidate[1];
u_control_prev[2] := u_mpc_candidate[2];
u_control_prev[3] := u_mpc_candidate[3];
u_control_prev[4] := u_mpc_candidate[4];
u_control_prev[5] := u_mpc_candidate[5];
u_control_prev[6] := u_mpc_candidate[6];
u_control_prev[7] := u_mpc_candidate[7];
u_control_prev[8] := u_mpc_candidate[8];
u_control_prev[9] := u_mpc_candidate[9];
u_control_prev[10] := u_mpc_candidate[10];
u_control_prev[11] := u_mpc_candidate[11];
u_control_prev[12] := u_mpc_candidate[12];
u_control_prev[13] := u_mpc_candidate[13];
u_control_prev[14] := u_mpc_candidate[14];
(* =================================================================================================== *)
(* PHASE 7: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (ISA-TR88.00.02)             *)
(* State Transitions, Dwell Timers, Interlocks, Automated Head Threading & Tailout Sequencer           *)
(* =================================================================================================== *)

(* Global SIF Trip Check overrides FSM into ABORTING *)
IF bSIF_EmergencyGapTripActive AND (nPackML_CurrentState <> 14) AND (nPackML_CurrentState <> 15) THEN
    nPackML_CurrentState := 14; (* Transition to ABORTING *)
    fPackML_StateDwellTimer := 0.0;
END_IF;

(* Detect State Entry and Exit Edges *)
bPackML_StateEntryEdge := (nPackML_CurrentState <> nPackML_PreviousState);
IF bPackML_StateEntryEdge THEN
    fPackML_StateDwellTimer := 0.0;
ELSE
    fPackML_StateDwellTimer := fPackML_StateDwellTimer + fCycleTime_dt;
END_IF;

(* Reset PackML High-Level Status Flags *)
bPackML_InExecute   := FALSE;
bPackML_InHolding   := FALSE;
bPackML_InSuspended := FALSE;
bPackML_InAborted   := FALSE;
bCoilCompletionDetected := FALSE;

(* PackML Primary State Machine Evaluation *)
CASE nPackML_CurrentState OF
    1: (* State 1: STOPPED *)
        sPackML_CurrentStateName := 'STOPPED';
        IF bCmdPackML_Reset AND bSIF_SafetySystemHealthy THEN
            nPackML_CurrentState := 17; (* Go to RESETTING *)
        END_IF;

    17: (* State 17: RESETTING *)
        sPackML_CurrentStateName := 'RESETTING';
        IF fPackML_StateDwellTimer >= 2.0 THEN
            nPackML_CurrentState := 3; (* Go to IDLE *)
        END_IF;

    3: (* State 3: IDLE *)
        sPackML_CurrentStateName := 'IDLE';
        IF bCmdPackML_Start AND bSIF_SafetySystemHealthy THEN
            nPackML_CurrentState := 2; (* Go to STARTING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    2: (* State 2: STARTING *)
        sPackML_CurrentStateName := 'STARTING';
        IF fPackML_StateDwellTimer >= 3.0 THEN
            nPackML_CurrentState := 10; (* Go to EXECUTE *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    10: (* State 10: EXECUTE — Active Hot Strip Continuous Rolling *)
        sPackML_CurrentStateName := 'EXECUTE';
        bPackML_InExecute := TRUE;

        (* Stand-by-Stand Hot Metal Bite Occupancy Tracking *)
        arrStandBiteOccupied[1] := (fF1_TotalRollForce_kN > 4500.0) OR bF1_StripPresenceHMD;
        arrStandBiteOccupied[2] := (fF2_TotalRollForce_kN > 4500.0) OR bF2_StripPresenceHMD;
        arrStandBiteOccupied[3] := (fF3_TotalRollForce_kN > 4500.0) OR bF3_StripPresenceHMD;
        arrStandBiteOccupied[4] := (fF4_TotalRollForce_kN > 4500.0) OR bF4_StripPresenceHMD;
        arrStandBiteOccupied[5] := (fF5_TotalRollForce_kN > 4500.0) OR bF5_StripPresenceHMD;
        arrStandBiteOccupied[6] := (fF6_TotalRollForce_kN > 4500.0) OR bF6_StripPresenceHMD;
        arrStandBiteOccupied[7] := (fF7_TotalRollForce_kN > 4500.0) OR bF7_StripPresenceHMD;

        (* Count Active Stands Currently Rolling Steel *)
        nActiveStandsInBiteCount := 0;
        IF arrStandBiteOccupied[1] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[2] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[3] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[4] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[5] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[6] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[7] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;

        (* Head Threading & Tailout Transitions *)
        IF bCmdAutoThreadEnable AND (nActiveStandsInBiteCount > 0) AND (nActiveStandsInBiteCount < 7) THEN
            bStripThreadingActive := TRUE;
        ELSE
            bStripThreadingActive := FALSE;
        END_IF;

        IF bCmdAutoTailoutEnable AND (nActiveStandsInBiteCount > 0) AND (nActiveStandsInBiteCount < 7) AND (NOT bEntryBarPresenceDetected) THEN
            bStripTailoutActive := TRUE;
        ELSE
            bStripTailoutActive := FALSE;
        END_IF;

        (* Operator State Change Commands *)
        IF bCmdPackML_Hold THEN
            nPackML_CurrentState := 7; (* Go to HOLDING *)
        ELSIF bCmdPackML_Suspend THEN
            nPackML_CurrentState := 5; (* Go to SUSPENDING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        ELSIF (nActiveStandsInBiteCount = 0) AND (NOT bEntryBarPresenceDetected) AND (fPackML_StateDwellTimer > 15.0) THEN
            nPackML_CurrentState := 11; (* Coil Complete -> Go to COMPLETING *)
        END_IF;

    7: (* State 7: HOLDING *)
        sPackML_CurrentStateName := 'HOLDING';
        bPackML_InHolding := TRUE;
        IF fPackML_StateDwellTimer >= 1.5 THEN
            nPackML_CurrentState := 8; (* Go to HELD *)
        END_IF;

    8: (* State 8: HELD *)
        sPackML_CurrentStateName := 'HELD';
        bPackML_InHolding := TRUE;
        IF bCmdPackML_Unhold THEN
            nPackML_CurrentState := 9; (* Go to UNHOLDING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    9: (* State 9: UNHOLDING *)
        sPackML_CurrentStateName := 'UNHOLDING';
        bPackML_InHolding := TRUE;
        IF fPackML_StateDwellTimer >= 1.5 THEN
            nPackML_CurrentState := 10; (* Return to EXECUTE *)
        END_IF;

    5: (* State 5: SUSPENDING *)
        sPackML_CurrentStateName := 'SUSPENDING';
        bPackML_InSuspended := TRUE;
        IF fPackML_StateDwellTimer >= 1.0 THEN
            nPackML_CurrentState := 4; (* Go to SUSPENDED *)
        END_IF;

    4: (* State 4: SUSPENDED *)
        sPackML_CurrentStateName := 'SUSPENDED';
        bPackML_InSuspended := TRUE;
        IF bCmdPackML_Unsuspend THEN
            nPackML_CurrentState := 6; (* Go to UNSUSPENDING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    6: (* State 6: UNSUSPENDING *)
        sPackML_CurrentStateName := 'UNSUSPENDING';
        bPackML_InSuspended := TRUE;
        IF fPackML_StateDwellTimer >= 1.0 THEN
            nPackML_CurrentState := 10; (* Return to EXECUTE *)
        END_IF;

    11: (* State 11: COMPLETING *)
        sPackML_CurrentStateName := 'COMPLETING';
        bCoilCompletionDetected := TRUE;
        IF fPackML_StateDwellTimer >= 2.0 THEN
            nPackML_CurrentState := 12; (* Go to COMPLETE *)
        END_IF;

    12: (* State 12: COMPLETE *)
        sPackML_CurrentStateName := 'COMPLETE';
        IF bCmdPackML_Reset THEN
            nPackML_CurrentState := 17; (* Go to RESETTING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    13: (* State 13: STOPPING *)
        sPackML_CurrentStateName := 'STOPPING';
        IF fPackML_StateDwellTimer >= 3.0 THEN
            nPackML_CurrentState := 1; (* Go to STOPPED *)
        END_IF;

    14: (* State 14: ABORTING *)
        sPackML_CurrentStateName := 'ABORTING';
        bPackML_InAborted := TRUE;
        IF fPackML_StateDwellTimer >= 1.0 THEN
            nPackML_CurrentState := 15; (* Go to ABORTED *)
        END_IF;

    15: (* State 15: ABORTED *)
        sPackML_CurrentStateName := 'ABORTED';
        bPackML_InAborted := TRUE;
        IF bCmdPackML_Clear AND (NOT bSIF_EmergencyGapTripActive) THEN
            nPackML_CurrentState := 16; (* Go to CLEARING *)
        END_IF;

    16: (* State 16: CLEARING *)
        sPackML_CurrentStateName := 'CLEARING';
        IF fPackML_StateDwellTimer >= 2.0 THEN
            nPackML_CurrentState := 1; (* Return to STOPPED *)
        END_IF;

    ELSE
        nPackML_CurrentState := 1; (* Safe Fallback to STOPPED *)
END_CASE;

nPackML_PreviousState := nPackML_CurrentState;
(* =================================================================================================== *)
(* PHASE 8: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                *)
(* 16 Process Channels: Stand Forces, Thickness, Temperature, Looper Tensions, Descaler Pressure       *)
(* =================================================================================================== *)

nTotalActiveAlarmsCount := 0;
bAnyCriticalAlarmActive := FALSE;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #01: Stand F1 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm01_MonitoredValue := fF1_TotalRollForce_kN;
fAlarm01_TripLimit_HH   := 38000.0;
fAlarm01_TripLimit_H    := 32000.0;
fAlarm01_TripLimit_L    := 4000.0;
fAlarm01_TripLimit_LL   := 2000.0;
fAlarm01_HysteresisBand := 500.0;
nAlarm01_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm01_MonitoredValue >= fAlarm01_TripLimit_HH THEN
    fAlarm01_Timer_HH := fAlarm01_Timer_HH + fCycleTime_dt;
    IF fAlarm01_Timer_HH >= fAlarm01_DebounceOnTime THEN
        bAlarm01_Active_HH  := TRUE;
        bAlarm01_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm01_MonitoredValue < (fAlarm01_TripLimit_HH - fAlarm01_HysteresisBand) THEN
    fAlarm01_Timer_HH := 0.0;
    bAlarm01_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm01_MonitoredValue >= fAlarm01_TripLimit_H THEN
    fAlarm01_Timer_H := fAlarm01_Timer_H + fCycleTime_dt;
    IF fAlarm01_Timer_H >= fAlarm01_DebounceOnTime THEN
        bAlarm01_Active_H := TRUE;
    END_IF;
ELSIF fAlarm01_MonitoredValue < (fAlarm01_TripLimit_H - fAlarm01_HysteresisBand) THEN
    fAlarm01_Timer_H := 0.0;
    bAlarm01_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm01_MonitoredValue <= fAlarm01_TripLimit_L THEN
    fAlarm01_Timer_L := fAlarm01_Timer_L + fCycleTime_dt;
    IF fAlarm01_Timer_L >= fAlarm01_DebounceOnTime THEN
        bAlarm01_Active_L := TRUE;
    END_IF;
ELSIF fAlarm01_MonitoredValue > (fAlarm01_TripLimit_L + fAlarm01_HysteresisBand) THEN
    fAlarm01_Timer_L := 0.0;
    bAlarm01_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm01_MonitoredValue <= fAlarm01_TripLimit_LL THEN
    fAlarm01_Timer_LL := fAlarm01_Timer_LL + fCycleTime_dt;
    IF fAlarm01_Timer_LL >= fAlarm01_DebounceOnTime THEN
        bAlarm01_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm01_MonitoredValue > (fAlarm01_TripLimit_LL + fAlarm01_HysteresisBand) THEN
    fAlarm01_Timer_LL := 0.0;
    bAlarm01_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm01_Latched_HH := FALSE;
END_IF;
IF bAlarm01_Active_HH OR bAlarm01_Active_H OR bAlarm01_Active_L OR bAlarm01_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #02: Stand F2 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm02_MonitoredValue := fF2_TotalRollForce_kN;
fAlarm02_TripLimit_HH   := 38000.0;
fAlarm02_TripLimit_H    := 32000.0;
fAlarm02_TripLimit_L    := 4000.0;
fAlarm02_TripLimit_LL   := 2000.0;
fAlarm02_HysteresisBand := 500.0;
nAlarm02_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm02_MonitoredValue >= fAlarm02_TripLimit_HH THEN
    fAlarm02_Timer_HH := fAlarm02_Timer_HH + fCycleTime_dt;
    IF fAlarm02_Timer_HH >= fAlarm02_DebounceOnTime THEN
        bAlarm02_Active_HH  := TRUE;
        bAlarm02_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm02_MonitoredValue < (fAlarm02_TripLimit_HH - fAlarm02_HysteresisBand) THEN
    fAlarm02_Timer_HH := 0.0;
    bAlarm02_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm02_MonitoredValue >= fAlarm02_TripLimit_H THEN
    fAlarm02_Timer_H := fAlarm02_Timer_H + fCycleTime_dt;
    IF fAlarm02_Timer_H >= fAlarm02_DebounceOnTime THEN
        bAlarm02_Active_H := TRUE;
    END_IF;
ELSIF fAlarm02_MonitoredValue < (fAlarm02_TripLimit_H - fAlarm02_HysteresisBand) THEN
    fAlarm02_Timer_H := 0.0;
    bAlarm02_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm02_MonitoredValue <= fAlarm02_TripLimit_L THEN
    fAlarm02_Timer_L := fAlarm02_Timer_L + fCycleTime_dt;
    IF fAlarm02_Timer_L >= fAlarm02_DebounceOnTime THEN
        bAlarm02_Active_L := TRUE;
    END_IF;
ELSIF fAlarm02_MonitoredValue > (fAlarm02_TripLimit_L + fAlarm02_HysteresisBand) THEN
    fAlarm02_Timer_L := 0.0;
    bAlarm02_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm02_MonitoredValue <= fAlarm02_TripLimit_LL THEN
    fAlarm02_Timer_LL := fAlarm02_Timer_LL + fCycleTime_dt;
    IF fAlarm02_Timer_LL >= fAlarm02_DebounceOnTime THEN
        bAlarm02_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm02_MonitoredValue > (fAlarm02_TripLimit_LL + fAlarm02_HysteresisBand) THEN
    fAlarm02_Timer_LL := 0.0;
    bAlarm02_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm02_Latched_HH := FALSE;
END_IF;
IF bAlarm02_Active_HH OR bAlarm02_Active_H OR bAlarm02_Active_L OR bAlarm02_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #03: Stand F3 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm03_MonitoredValue := fF3_TotalRollForce_kN;
fAlarm03_TripLimit_HH   := 38000.0;
fAlarm03_TripLimit_H    := 32000.0;
fAlarm03_TripLimit_L    := 4000.0;
fAlarm03_TripLimit_LL   := 2000.0;
fAlarm03_HysteresisBand := 500.0;
nAlarm03_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm03_MonitoredValue >= fAlarm03_TripLimit_HH THEN
    fAlarm03_Timer_HH := fAlarm03_Timer_HH + fCycleTime_dt;
    IF fAlarm03_Timer_HH >= fAlarm03_DebounceOnTime THEN
        bAlarm03_Active_HH  := TRUE;
        bAlarm03_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm03_MonitoredValue < (fAlarm03_TripLimit_HH - fAlarm03_HysteresisBand) THEN
    fAlarm03_Timer_HH := 0.0;
    bAlarm03_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm03_MonitoredValue >= fAlarm03_TripLimit_H THEN
    fAlarm03_Timer_H := fAlarm03_Timer_H + fCycleTime_dt;
    IF fAlarm03_Timer_H >= fAlarm03_DebounceOnTime THEN
        bAlarm03_Active_H := TRUE;
    END_IF;
ELSIF fAlarm03_MonitoredValue < (fAlarm03_TripLimit_H - fAlarm03_HysteresisBand) THEN
    fAlarm03_Timer_H := 0.0;
    bAlarm03_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm03_MonitoredValue <= fAlarm03_TripLimit_L THEN
    fAlarm03_Timer_L := fAlarm03_Timer_L + fCycleTime_dt;
    IF fAlarm03_Timer_L >= fAlarm03_DebounceOnTime THEN
        bAlarm03_Active_L := TRUE;
    END_IF;
ELSIF fAlarm03_MonitoredValue > (fAlarm03_TripLimit_L + fAlarm03_HysteresisBand) THEN
    fAlarm03_Timer_L := 0.0;
    bAlarm03_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm03_MonitoredValue <= fAlarm03_TripLimit_LL THEN
    fAlarm03_Timer_LL := fAlarm03_Timer_LL + fCycleTime_dt;
    IF fAlarm03_Timer_LL >= fAlarm03_DebounceOnTime THEN
        bAlarm03_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm03_MonitoredValue > (fAlarm03_TripLimit_LL + fAlarm03_HysteresisBand) THEN
    fAlarm03_Timer_LL := 0.0;
    bAlarm03_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm03_Latched_HH := FALSE;
END_IF;
IF bAlarm03_Active_HH OR bAlarm03_Active_H OR bAlarm03_Active_L OR bAlarm03_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #04: Stand F4 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm04_MonitoredValue := fF4_TotalRollForce_kN;
fAlarm04_TripLimit_HH   := 38000.0;
fAlarm04_TripLimit_H    := 32000.0;
fAlarm04_TripLimit_L    := 4000.0;
fAlarm04_TripLimit_LL   := 2000.0;
fAlarm04_HysteresisBand := 500.0;
nAlarm04_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm04_MonitoredValue >= fAlarm04_TripLimit_HH THEN
    fAlarm04_Timer_HH := fAlarm04_Timer_HH + fCycleTime_dt;
    IF fAlarm04_Timer_HH >= fAlarm04_DebounceOnTime THEN
        bAlarm04_Active_HH  := TRUE;
        bAlarm04_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm04_MonitoredValue < (fAlarm04_TripLimit_HH - fAlarm04_HysteresisBand) THEN
    fAlarm04_Timer_HH := 0.0;
    bAlarm04_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm04_MonitoredValue >= fAlarm04_TripLimit_H THEN
    fAlarm04_Timer_H := fAlarm04_Timer_H + fCycleTime_dt;
    IF fAlarm04_Timer_H >= fAlarm04_DebounceOnTime THEN
        bAlarm04_Active_H := TRUE;
    END_IF;
ELSIF fAlarm04_MonitoredValue < (fAlarm04_TripLimit_H - fAlarm04_HysteresisBand) THEN
    fAlarm04_Timer_H := 0.0;
    bAlarm04_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm04_MonitoredValue <= fAlarm04_TripLimit_L THEN
    fAlarm04_Timer_L := fAlarm04_Timer_L + fCycleTime_dt;
    IF fAlarm04_Timer_L >= fAlarm04_DebounceOnTime THEN
        bAlarm04_Active_L := TRUE;
    END_IF;
ELSIF fAlarm04_MonitoredValue > (fAlarm04_TripLimit_L + fAlarm04_HysteresisBand) THEN
    fAlarm04_Timer_L := 0.0;
    bAlarm04_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm04_MonitoredValue <= fAlarm04_TripLimit_LL THEN
    fAlarm04_Timer_LL := fAlarm04_Timer_LL + fCycleTime_dt;
    IF fAlarm04_Timer_LL >= fAlarm04_DebounceOnTime THEN
        bAlarm04_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm04_MonitoredValue > (fAlarm04_TripLimit_LL + fAlarm04_HysteresisBand) THEN
    fAlarm04_Timer_LL := 0.0;
    bAlarm04_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm04_Latched_HH := FALSE;
END_IF;
IF bAlarm04_Active_HH OR bAlarm04_Active_H OR bAlarm04_Active_L OR bAlarm04_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #05: Stand F5 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm05_MonitoredValue := fF5_TotalRollForce_kN;
fAlarm05_TripLimit_HH   := 35000.0;
fAlarm05_TripLimit_H    := 30000.0;
fAlarm05_TripLimit_L    := 3500.0;
fAlarm05_TripLimit_LL   := 1800.0;
fAlarm05_HysteresisBand := 500.0;
nAlarm05_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm05_MonitoredValue >= fAlarm05_TripLimit_HH THEN
    fAlarm05_Timer_HH := fAlarm05_Timer_HH + fCycleTime_dt;
    IF fAlarm05_Timer_HH >= fAlarm05_DebounceOnTime THEN
        bAlarm05_Active_HH  := TRUE;
        bAlarm05_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm05_MonitoredValue < (fAlarm05_TripLimit_HH - fAlarm05_HysteresisBand) THEN
    fAlarm05_Timer_HH := 0.0;
    bAlarm05_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm05_MonitoredValue >= fAlarm05_TripLimit_H THEN
    fAlarm05_Timer_H := fAlarm05_Timer_H + fCycleTime_dt;
    IF fAlarm05_Timer_H >= fAlarm05_DebounceOnTime THEN
        bAlarm05_Active_H := TRUE;
    END_IF;
ELSIF fAlarm05_MonitoredValue < (fAlarm05_TripLimit_H - fAlarm05_HysteresisBand) THEN
    fAlarm05_Timer_H := 0.0;
    bAlarm05_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm05_MonitoredValue <= fAlarm05_TripLimit_L THEN
    fAlarm05_Timer_L := fAlarm05_Timer_L + fCycleTime_dt;
    IF fAlarm05_Timer_L >= fAlarm05_DebounceOnTime THEN
        bAlarm05_Active_L := TRUE;
    END_IF;
ELSIF fAlarm05_MonitoredValue > (fAlarm05_TripLimit_L + fAlarm05_HysteresisBand) THEN
    fAlarm05_Timer_L := 0.0;
    bAlarm05_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm05_MonitoredValue <= fAlarm05_TripLimit_LL THEN
    fAlarm05_Timer_LL := fAlarm05_Timer_LL + fCycleTime_dt;
    IF fAlarm05_Timer_LL >= fAlarm05_DebounceOnTime THEN
        bAlarm05_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm05_MonitoredValue > (fAlarm05_TripLimit_LL + fAlarm05_HysteresisBand) THEN
    fAlarm05_Timer_LL := 0.0;
    bAlarm05_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm05_Latched_HH := FALSE;
END_IF;
IF bAlarm05_Active_HH OR bAlarm05_Active_H OR bAlarm05_Active_L OR bAlarm05_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #06: Stand F6 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm06_MonitoredValue := fF6_TotalRollForce_kN;
fAlarm06_TripLimit_HH   := 32000.0;
fAlarm06_TripLimit_H    := 27000.0;
fAlarm06_TripLimit_L    := 3000.0;
fAlarm06_TripLimit_LL   := 1500.0;
fAlarm06_HysteresisBand := 500.0;
nAlarm06_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm06_MonitoredValue >= fAlarm06_TripLimit_HH THEN
    fAlarm06_Timer_HH := fAlarm06_Timer_HH + fCycleTime_dt;
    IF fAlarm06_Timer_HH >= fAlarm06_DebounceOnTime THEN
        bAlarm06_Active_HH  := TRUE;
        bAlarm06_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm06_MonitoredValue < (fAlarm06_TripLimit_HH - fAlarm06_HysteresisBand) THEN
    fAlarm06_Timer_HH := 0.0;
    bAlarm06_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm06_MonitoredValue >= fAlarm06_TripLimit_H THEN
    fAlarm06_Timer_H := fAlarm06_Timer_H + fCycleTime_dt;
    IF fAlarm06_Timer_H >= fAlarm06_DebounceOnTime THEN
        bAlarm06_Active_H := TRUE;
    END_IF;
ELSIF fAlarm06_MonitoredValue < (fAlarm06_TripLimit_H - fAlarm06_HysteresisBand) THEN
    fAlarm06_Timer_H := 0.0;
    bAlarm06_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm06_MonitoredValue <= fAlarm06_TripLimit_L THEN
    fAlarm06_Timer_L := fAlarm06_Timer_L + fCycleTime_dt;
    IF fAlarm06_Timer_L >= fAlarm06_DebounceOnTime THEN
        bAlarm06_Active_L := TRUE;
    END_IF;
ELSIF fAlarm06_MonitoredValue > (fAlarm06_TripLimit_L + fAlarm06_HysteresisBand) THEN
    fAlarm06_Timer_L := 0.0;
    bAlarm06_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm06_MonitoredValue <= fAlarm06_TripLimit_LL THEN
    fAlarm06_Timer_LL := fAlarm06_Timer_LL + fCycleTime_dt;
    IF fAlarm06_Timer_LL >= fAlarm06_DebounceOnTime THEN
        bAlarm06_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm06_MonitoredValue > (fAlarm06_TripLimit_LL + fAlarm06_HysteresisBand) THEN
    fAlarm06_Timer_LL := 0.0;
    bAlarm06_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm06_Latched_HH := FALSE;
END_IF;
IF bAlarm06_Active_HH OR bAlarm06_Active_H OR bAlarm06_Active_L OR bAlarm06_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #07: Stand F7 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm07_MonitoredValue := fF7_TotalRollForce_kN;
fAlarm07_TripLimit_HH   := 28000.0;
fAlarm07_TripLimit_H    := 24000.0;
fAlarm07_TripLimit_L    := 2500.0;
fAlarm07_TripLimit_LL   := 1200.0;
fAlarm07_HysteresisBand := 500.0;
nAlarm07_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm07_MonitoredValue >= fAlarm07_TripLimit_HH THEN
    fAlarm07_Timer_HH := fAlarm07_Timer_HH + fCycleTime_dt;
    IF fAlarm07_Timer_HH >= fAlarm07_DebounceOnTime THEN
        bAlarm07_Active_HH  := TRUE;
        bAlarm07_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm07_MonitoredValue < (fAlarm07_TripLimit_HH - fAlarm07_HysteresisBand) THEN
    fAlarm07_Timer_HH := 0.0;
    bAlarm07_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm07_MonitoredValue >= fAlarm07_TripLimit_H THEN
    fAlarm07_Timer_H := fAlarm07_Timer_H + fCycleTime_dt;
    IF fAlarm07_Timer_H >= fAlarm07_DebounceOnTime THEN
        bAlarm07_Active_H := TRUE;
    END_IF;
ELSIF fAlarm07_MonitoredValue < (fAlarm07_TripLimit_H - fAlarm07_HysteresisBand) THEN
    fAlarm07_Timer_H := 0.0;
    bAlarm07_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm07_MonitoredValue <= fAlarm07_TripLimit_L THEN
    fAlarm07_Timer_L := fAlarm07_Timer_L + fCycleTime_dt;
    IF fAlarm07_Timer_L >= fAlarm07_DebounceOnTime THEN
        bAlarm07_Active_L := TRUE;
    END_IF;
ELSIF fAlarm07_MonitoredValue > (fAlarm07_TripLimit_L + fAlarm07_HysteresisBand) THEN
    fAlarm07_Timer_L := 0.0;
    bAlarm07_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm07_MonitoredValue <= fAlarm07_TripLimit_LL THEN
    fAlarm07_Timer_LL := fAlarm07_Timer_LL + fCycleTime_dt;
    IF fAlarm07_Timer_LL >= fAlarm07_DebounceOnTime THEN
        bAlarm07_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm07_MonitoredValue > (fAlarm07_TripLimit_LL + fAlarm07_HysteresisBand) THEN
    fAlarm07_Timer_LL := 0.0;
    bAlarm07_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm07_Latched_HH := FALSE;
END_IF;
IF bAlarm07_Active_HH OR bAlarm07_Active_H OR bAlarm07_Active_L OR bAlarm07_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #08: Exit Strip Thickness Deviation [um] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm08_MonitoredValue := fExitStripThicknessError_um;
fAlarm08_TripLimit_HH   := 120.0;
fAlarm08_TripLimit_H    := 60.0;
fAlarm08_TripLimit_L    := -60.0;
fAlarm08_TripLimit_LL   := -120.0;
fAlarm08_HysteresisBand := 10.0;
nAlarm08_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm08_MonitoredValue >= fAlarm08_TripLimit_HH THEN
    fAlarm08_Timer_HH := fAlarm08_Timer_HH + fCycleTime_dt;
    IF fAlarm08_Timer_HH >= fAlarm08_DebounceOnTime THEN
        bAlarm08_Active_HH  := TRUE;
        bAlarm08_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm08_MonitoredValue < (fAlarm08_TripLimit_HH - fAlarm08_HysteresisBand) THEN
    fAlarm08_Timer_HH := 0.0;
    bAlarm08_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm08_MonitoredValue >= fAlarm08_TripLimit_H THEN
    fAlarm08_Timer_H := fAlarm08_Timer_H + fCycleTime_dt;
    IF fAlarm08_Timer_H >= fAlarm08_DebounceOnTime THEN
        bAlarm08_Active_H := TRUE;
    END_IF;
ELSIF fAlarm08_MonitoredValue < (fAlarm08_TripLimit_H - fAlarm08_HysteresisBand) THEN
    fAlarm08_Timer_H := 0.0;
    bAlarm08_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm08_MonitoredValue <= fAlarm08_TripLimit_L THEN
    fAlarm08_Timer_L := fAlarm08_Timer_L + fCycleTime_dt;
    IF fAlarm08_Timer_L >= fAlarm08_DebounceOnTime THEN
        bAlarm08_Active_L := TRUE;
    END_IF;
ELSIF fAlarm08_MonitoredValue > (fAlarm08_TripLimit_L + fAlarm08_HysteresisBand) THEN
    fAlarm08_Timer_L := 0.0;
    bAlarm08_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm08_MonitoredValue <= fAlarm08_TripLimit_LL THEN
    fAlarm08_Timer_LL := fAlarm08_Timer_LL + fCycleTime_dt;
    IF fAlarm08_Timer_LL >= fAlarm08_DebounceOnTime THEN
        bAlarm08_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm08_MonitoredValue > (fAlarm08_TripLimit_LL + fAlarm08_HysteresisBand) THEN
    fAlarm08_Timer_LL := 0.0;
    bAlarm08_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm08_Latched_HH := FALSE;
END_IF;
IF bAlarm08_Active_HH OR bAlarm08_Active_H OR bAlarm08_Active_L OR bAlarm08_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #09: F7 Exit Finishing Delivery Temp [deg C] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm09_MonitoredValue := fExitFinishingTempVoted_degC;
fAlarm09_TripLimit_HH   := 950.0;
fAlarm09_TripLimit_H    := 925.0;
fAlarm09_TripLimit_L    := 845.0;
fAlarm09_TripLimit_LL   := 815.0;
fAlarm09_HysteresisBand := 15.0;
nAlarm09_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm09_MonitoredValue >= fAlarm09_TripLimit_HH THEN
    fAlarm09_Timer_HH := fAlarm09_Timer_HH + fCycleTime_dt;
    IF fAlarm09_Timer_HH >= fAlarm09_DebounceOnTime THEN
        bAlarm09_Active_HH  := TRUE;
        bAlarm09_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm09_MonitoredValue < (fAlarm09_TripLimit_HH - fAlarm09_HysteresisBand) THEN
    fAlarm09_Timer_HH := 0.0;
    bAlarm09_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm09_MonitoredValue >= fAlarm09_TripLimit_H THEN
    fAlarm09_Timer_H := fAlarm09_Timer_H + fCycleTime_dt;
    IF fAlarm09_Timer_H >= fAlarm09_DebounceOnTime THEN
        bAlarm09_Active_H := TRUE;
    END_IF;
ELSIF fAlarm09_MonitoredValue < (fAlarm09_TripLimit_H - fAlarm09_HysteresisBand) THEN
    fAlarm09_Timer_H := 0.0;
    bAlarm09_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm09_MonitoredValue <= fAlarm09_TripLimit_L THEN
    fAlarm09_Timer_L := fAlarm09_Timer_L + fCycleTime_dt;
    IF fAlarm09_Timer_L >= fAlarm09_DebounceOnTime THEN
        bAlarm09_Active_L := TRUE;
    END_IF;
ELSIF fAlarm09_MonitoredValue > (fAlarm09_TripLimit_L + fAlarm09_HysteresisBand) THEN
    fAlarm09_Timer_L := 0.0;
    bAlarm09_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm09_MonitoredValue <= fAlarm09_TripLimit_LL THEN
    fAlarm09_Timer_LL := fAlarm09_Timer_LL + fCycleTime_dt;
    IF fAlarm09_Timer_LL >= fAlarm09_DebounceOnTime THEN
        bAlarm09_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm09_MonitoredValue > (fAlarm09_TripLimit_LL + fAlarm09_HysteresisBand) THEN
    fAlarm09_Timer_LL := 0.0;
    bAlarm09_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm09_Latched_HH := FALSE;
END_IF;
IF bAlarm09_Active_HH OR bAlarm09_Active_H OR bAlarm09_Active_L OR bAlarm09_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #10: Looper L1 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm10_MonitoredValue := fL1_EstimatedSpecificTension;
fAlarm10_TripLimit_HH   := 32.0;
fAlarm10_TripLimit_H    := 26.0;
fAlarm10_TripLimit_L    := 6.0;
fAlarm10_TripLimit_LL   := 2.5;
fAlarm10_HysteresisBand := 1.5;
nAlarm10_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm10_MonitoredValue >= fAlarm10_TripLimit_HH THEN
    fAlarm10_Timer_HH := fAlarm10_Timer_HH + fCycleTime_dt;
    IF fAlarm10_Timer_HH >= fAlarm10_DebounceOnTime THEN
        bAlarm10_Active_HH  := TRUE;
        bAlarm10_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm10_MonitoredValue < (fAlarm10_TripLimit_HH - fAlarm10_HysteresisBand) THEN
    fAlarm10_Timer_HH := 0.0;
    bAlarm10_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm10_MonitoredValue >= fAlarm10_TripLimit_H THEN
    fAlarm10_Timer_H := fAlarm10_Timer_H + fCycleTime_dt;
    IF fAlarm10_Timer_H >= fAlarm10_DebounceOnTime THEN
        bAlarm10_Active_H := TRUE;
    END_IF;
ELSIF fAlarm10_MonitoredValue < (fAlarm10_TripLimit_H - fAlarm10_HysteresisBand) THEN
    fAlarm10_Timer_H := 0.0;
    bAlarm10_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm10_MonitoredValue <= fAlarm10_TripLimit_L THEN
    fAlarm10_Timer_L := fAlarm10_Timer_L + fCycleTime_dt;
    IF fAlarm10_Timer_L >= fAlarm10_DebounceOnTime THEN
        bAlarm10_Active_L := TRUE;
    END_IF;
ELSIF fAlarm10_MonitoredValue > (fAlarm10_TripLimit_L + fAlarm10_HysteresisBand) THEN
    fAlarm10_Timer_L := 0.0;
    bAlarm10_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm10_MonitoredValue <= fAlarm10_TripLimit_LL THEN
    fAlarm10_Timer_LL := fAlarm10_Timer_LL + fCycleTime_dt;
    IF fAlarm10_Timer_LL >= fAlarm10_DebounceOnTime THEN
        bAlarm10_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm10_MonitoredValue > (fAlarm10_TripLimit_LL + fAlarm10_HysteresisBand) THEN
    fAlarm10_Timer_LL := 0.0;
    bAlarm10_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm10_Latched_HH := FALSE;
END_IF;
IF bAlarm10_Active_HH OR bAlarm10_Active_H OR bAlarm10_Active_L OR bAlarm10_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #11: Looper L2 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm11_MonitoredValue := fL2_EstimatedSpecificTension;
fAlarm11_TripLimit_HH   := 32.0;
fAlarm11_TripLimit_H    := 26.0;
fAlarm11_TripLimit_L    := 6.0;
fAlarm11_TripLimit_LL   := 2.5;
fAlarm11_HysteresisBand := 1.5;
nAlarm11_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm11_MonitoredValue >= fAlarm11_TripLimit_HH THEN
    fAlarm11_Timer_HH := fAlarm11_Timer_HH + fCycleTime_dt;
    IF fAlarm11_Timer_HH >= fAlarm11_DebounceOnTime THEN
        bAlarm11_Active_HH  := TRUE;
        bAlarm11_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm11_MonitoredValue < (fAlarm11_TripLimit_HH - fAlarm11_HysteresisBand) THEN
    fAlarm11_Timer_HH := 0.0;
    bAlarm11_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm11_MonitoredValue >= fAlarm11_TripLimit_H THEN
    fAlarm11_Timer_H := fAlarm11_Timer_H + fCycleTime_dt;
    IF fAlarm11_Timer_H >= fAlarm11_DebounceOnTime THEN
        bAlarm11_Active_H := TRUE;
    END_IF;
ELSIF fAlarm11_MonitoredValue < (fAlarm11_TripLimit_H - fAlarm11_HysteresisBand) THEN
    fAlarm11_Timer_H := 0.0;
    bAlarm11_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm11_MonitoredValue <= fAlarm11_TripLimit_L THEN
    fAlarm11_Timer_L := fAlarm11_Timer_L + fCycleTime_dt;
    IF fAlarm11_Timer_L >= fAlarm11_DebounceOnTime THEN
        bAlarm11_Active_L := TRUE;
    END_IF;
ELSIF fAlarm11_MonitoredValue > (fAlarm11_TripLimit_L + fAlarm11_HysteresisBand) THEN
    fAlarm11_Timer_L := 0.0;
    bAlarm11_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm11_MonitoredValue <= fAlarm11_TripLimit_LL THEN
    fAlarm11_Timer_LL := fAlarm11_Timer_LL + fCycleTime_dt;
    IF fAlarm11_Timer_LL >= fAlarm11_DebounceOnTime THEN
        bAlarm11_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm11_MonitoredValue > (fAlarm11_TripLimit_LL + fAlarm11_HysteresisBand) THEN
    fAlarm11_Timer_LL := 0.0;
    bAlarm11_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm11_Latched_HH := FALSE;
END_IF;
IF bAlarm11_Active_HH OR bAlarm11_Active_H OR bAlarm11_Active_L OR bAlarm11_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #12: Looper L3 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm12_MonitoredValue := fL3_EstimatedSpecificTension;
fAlarm12_TripLimit_HH   := 34.0;
fAlarm12_TripLimit_H    := 28.0;
fAlarm12_TripLimit_L    := 6.5;
fAlarm12_TripLimit_LL   := 2.5;
fAlarm12_HysteresisBand := 1.5;
nAlarm12_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm12_MonitoredValue >= fAlarm12_TripLimit_HH THEN
    fAlarm12_Timer_HH := fAlarm12_Timer_HH + fCycleTime_dt;
    IF fAlarm12_Timer_HH >= fAlarm12_DebounceOnTime THEN
        bAlarm12_Active_HH  := TRUE;
        bAlarm12_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm12_MonitoredValue < (fAlarm12_TripLimit_HH - fAlarm12_HysteresisBand) THEN
    fAlarm12_Timer_HH := 0.0;
    bAlarm12_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm12_MonitoredValue >= fAlarm12_TripLimit_H THEN
    fAlarm12_Timer_H := fAlarm12_Timer_H + fCycleTime_dt;
    IF fAlarm12_Timer_H >= fAlarm12_DebounceOnTime THEN
        bAlarm12_Active_H := TRUE;
    END_IF;
ELSIF fAlarm12_MonitoredValue < (fAlarm12_TripLimit_H - fAlarm12_HysteresisBand) THEN
    fAlarm12_Timer_H := 0.0;
    bAlarm12_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm12_MonitoredValue <= fAlarm12_TripLimit_L THEN
    fAlarm12_Timer_L := fAlarm12_Timer_L + fCycleTime_dt;
    IF fAlarm12_Timer_L >= fAlarm12_DebounceOnTime THEN
        bAlarm12_Active_L := TRUE;
    END_IF;
ELSIF fAlarm12_MonitoredValue > (fAlarm12_TripLimit_L + fAlarm12_HysteresisBand) THEN
    fAlarm12_Timer_L := 0.0;
    bAlarm12_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm12_MonitoredValue <= fAlarm12_TripLimit_LL THEN
    fAlarm12_Timer_LL := fAlarm12_Timer_LL + fCycleTime_dt;
    IF fAlarm12_Timer_LL >= fAlarm12_DebounceOnTime THEN
        bAlarm12_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm12_MonitoredValue > (fAlarm12_TripLimit_LL + fAlarm12_HysteresisBand) THEN
    fAlarm12_Timer_LL := 0.0;
    bAlarm12_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm12_Latched_HH := FALSE;
END_IF;
IF bAlarm12_Active_HH OR bAlarm12_Active_H OR bAlarm12_Active_L OR bAlarm12_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #13: Looper L4 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm13_MonitoredValue := fL4_EstimatedSpecificTension;
fAlarm13_TripLimit_HH   := 34.0;
fAlarm13_TripLimit_H    := 28.0;
fAlarm13_TripLimit_L    := 7.0;
fAlarm13_TripLimit_LL   := 3.0;
fAlarm13_HysteresisBand := 1.5;
nAlarm13_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm13_MonitoredValue >= fAlarm13_TripLimit_HH THEN
    fAlarm13_Timer_HH := fAlarm13_Timer_HH + fCycleTime_dt;
    IF fAlarm13_Timer_HH >= fAlarm13_DebounceOnTime THEN
        bAlarm13_Active_HH  := TRUE;
        bAlarm13_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm13_MonitoredValue < (fAlarm13_TripLimit_HH - fAlarm13_HysteresisBand) THEN
    fAlarm13_Timer_HH := 0.0;
    bAlarm13_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm13_MonitoredValue >= fAlarm13_TripLimit_H THEN
    fAlarm13_Timer_H := fAlarm13_Timer_H + fCycleTime_dt;
    IF fAlarm13_Timer_H >= fAlarm13_DebounceOnTime THEN
        bAlarm13_Active_H := TRUE;
    END_IF;
ELSIF fAlarm13_MonitoredValue < (fAlarm13_TripLimit_H - fAlarm13_HysteresisBand) THEN
    fAlarm13_Timer_H := 0.0;
    bAlarm13_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm13_MonitoredValue <= fAlarm13_TripLimit_L THEN
    fAlarm13_Timer_L := fAlarm13_Timer_L + fCycleTime_dt;
    IF fAlarm13_Timer_L >= fAlarm13_DebounceOnTime THEN
        bAlarm13_Active_L := TRUE;
    END_IF;
ELSIF fAlarm13_MonitoredValue > (fAlarm13_TripLimit_L + fAlarm13_HysteresisBand) THEN
    fAlarm13_Timer_L := 0.0;
    bAlarm13_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm13_MonitoredValue <= fAlarm13_TripLimit_LL THEN
    fAlarm13_Timer_LL := fAlarm13_Timer_LL + fCycleTime_dt;
    IF fAlarm13_Timer_LL >= fAlarm13_DebounceOnTime THEN
        bAlarm13_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm13_MonitoredValue > (fAlarm13_TripLimit_LL + fAlarm13_HysteresisBand) THEN
    fAlarm13_Timer_LL := 0.0;
    bAlarm13_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm13_Latched_HH := FALSE;
END_IF;
IF bAlarm13_Active_HH OR bAlarm13_Active_H OR bAlarm13_Active_L OR bAlarm13_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #14: Looper L5 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm14_MonitoredValue := fL5_EstimatedSpecificTension;
fAlarm14_TripLimit_HH   := 36.0;
fAlarm14_TripLimit_H    := 30.0;
fAlarm14_TripLimit_L    := 7.5;
fAlarm14_TripLimit_LL   := 3.5;
fAlarm14_HysteresisBand := 1.5;
nAlarm14_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm14_MonitoredValue >= fAlarm14_TripLimit_HH THEN
    fAlarm14_Timer_HH := fAlarm14_Timer_HH + fCycleTime_dt;
    IF fAlarm14_Timer_HH >= fAlarm14_DebounceOnTime THEN
        bAlarm14_Active_HH  := TRUE;
        bAlarm14_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm14_MonitoredValue < (fAlarm14_TripLimit_HH - fAlarm14_HysteresisBand) THEN
    fAlarm14_Timer_HH := 0.0;
    bAlarm14_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm14_MonitoredValue >= fAlarm14_TripLimit_H THEN
    fAlarm14_Timer_H := fAlarm14_Timer_H + fCycleTime_dt;
    IF fAlarm14_Timer_H >= fAlarm14_DebounceOnTime THEN
        bAlarm14_Active_H := TRUE;
    END_IF;
ELSIF fAlarm14_MonitoredValue < (fAlarm14_TripLimit_H - fAlarm14_HysteresisBand) THEN
    fAlarm14_Timer_H := 0.0;
    bAlarm14_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm14_MonitoredValue <= fAlarm14_TripLimit_L THEN
    fAlarm14_Timer_L := fAlarm14_Timer_L + fCycleTime_dt;
    IF fAlarm14_Timer_L >= fAlarm14_DebounceOnTime THEN
        bAlarm14_Active_L := TRUE;
    END_IF;
ELSIF fAlarm14_MonitoredValue > (fAlarm14_TripLimit_L + fAlarm14_HysteresisBand) THEN
    fAlarm14_Timer_L := 0.0;
    bAlarm14_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm14_MonitoredValue <= fAlarm14_TripLimit_LL THEN
    fAlarm14_Timer_LL := fAlarm14_Timer_LL + fCycleTime_dt;
    IF fAlarm14_Timer_LL >= fAlarm14_DebounceOnTime THEN
        bAlarm14_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm14_MonitoredValue > (fAlarm14_TripLimit_LL + fAlarm14_HysteresisBand) THEN
    fAlarm14_Timer_LL := 0.0;
    bAlarm14_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm14_Latched_HH := FALSE;
END_IF;
IF bAlarm14_Active_HH OR bAlarm14_Active_H OR bAlarm14_Active_L OR bAlarm14_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #15: Looper L6 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm15_MonitoredValue := fL6_EstimatedSpecificTension;
fAlarm15_TripLimit_HH   := 38.0;
fAlarm15_TripLimit_H    := 32.0;
fAlarm15_TripLimit_L    := 8.0;
fAlarm15_TripLimit_LL   := 4.0;
fAlarm15_HysteresisBand := 1.5;
nAlarm15_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm15_MonitoredValue >= fAlarm15_TripLimit_HH THEN
    fAlarm15_Timer_HH := fAlarm15_Timer_HH + fCycleTime_dt;
    IF fAlarm15_Timer_HH >= fAlarm15_DebounceOnTime THEN
        bAlarm15_Active_HH  := TRUE;
        bAlarm15_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm15_MonitoredValue < (fAlarm15_TripLimit_HH - fAlarm15_HysteresisBand) THEN
    fAlarm15_Timer_HH := 0.0;
    bAlarm15_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm15_MonitoredValue >= fAlarm15_TripLimit_H THEN
    fAlarm15_Timer_H := fAlarm15_Timer_H + fCycleTime_dt;
    IF fAlarm15_Timer_H >= fAlarm15_DebounceOnTime THEN
        bAlarm15_Active_H := TRUE;
    END_IF;
ELSIF fAlarm15_MonitoredValue < (fAlarm15_TripLimit_H - fAlarm15_HysteresisBand) THEN
    fAlarm15_Timer_H := 0.0;
    bAlarm15_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm15_MonitoredValue <= fAlarm15_TripLimit_L THEN
    fAlarm15_Timer_L := fAlarm15_Timer_L + fCycleTime_dt;
    IF fAlarm15_Timer_L >= fAlarm15_DebounceOnTime THEN
        bAlarm15_Active_L := TRUE;
    END_IF;
ELSIF fAlarm15_MonitoredValue > (fAlarm15_TripLimit_L + fAlarm15_HysteresisBand) THEN
    fAlarm15_Timer_L := 0.0;
    bAlarm15_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm15_MonitoredValue <= fAlarm15_TripLimit_LL THEN
    fAlarm15_Timer_LL := fAlarm15_Timer_LL + fCycleTime_dt;
    IF fAlarm15_Timer_LL >= fAlarm15_DebounceOnTime THEN
        bAlarm15_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm15_MonitoredValue > (fAlarm15_TripLimit_LL + fAlarm15_HysteresisBand) THEN
    fAlarm15_Timer_LL := 0.0;
    bAlarm15_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm15_Latched_HH := FALSE;
END_IF;
IF bAlarm15_Active_HH OR bAlarm15_Active_H OR bAlarm15_Active_L OR bAlarm15_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #16: Primary High-Pressure Descaler [bar] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm16_MonitoredValue := fDescalingHeaderPressure;
fAlarm16_TripLimit_HH   := 225.0;
fAlarm16_TripLimit_H    := 210.0;
fAlarm16_TripLimit_L    := 145.0;
fAlarm16_TripLimit_LL   := 120.0;
fAlarm16_HysteresisBand := 8.0;
nAlarm16_PriorityLevel  := 2;

(* High-High Critical Trip Evaluation *)
IF fAlarm16_MonitoredValue >= fAlarm16_TripLimit_HH THEN
    fAlarm16_Timer_HH := fAlarm16_Timer_HH + fCycleTime_dt;
    IF fAlarm16_Timer_HH >= fAlarm16_DebounceOnTime THEN
        bAlarm16_Active_HH  := TRUE;
        bAlarm16_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm16_MonitoredValue < (fAlarm16_TripLimit_HH - fAlarm16_HysteresisBand) THEN
    fAlarm16_Timer_HH := 0.0;
    bAlarm16_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm16_MonitoredValue >= fAlarm16_TripLimit_H THEN
    fAlarm16_Timer_H := fAlarm16_Timer_H + fCycleTime_dt;
    IF fAlarm16_Timer_H >= fAlarm16_DebounceOnTime THEN
        bAlarm16_Active_H := TRUE;
    END_IF;
ELSIF fAlarm16_MonitoredValue < (fAlarm16_TripLimit_H - fAlarm16_HysteresisBand) THEN
    fAlarm16_Timer_H := 0.0;
    bAlarm16_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm16_MonitoredValue <= fAlarm16_TripLimit_L THEN
    fAlarm16_Timer_L := fAlarm16_Timer_L + fCycleTime_dt;
    IF fAlarm16_Timer_L >= fAlarm16_DebounceOnTime THEN
        bAlarm16_Active_L := TRUE;
    END_IF;
ELSIF fAlarm16_MonitoredValue > (fAlarm16_TripLimit_L + fAlarm16_HysteresisBand) THEN
    fAlarm16_Timer_L := 0.0;
    bAlarm16_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm16_MonitoredValue <= fAlarm16_TripLimit_LL THEN
    fAlarm16_Timer_LL := fAlarm16_Timer_LL + fCycleTime_dt;
    IF fAlarm16_Timer_LL >= fAlarm16_DebounceOnTime THEN
        bAlarm16_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm16_MonitoredValue > (fAlarm16_TripLimit_LL + fAlarm16_HysteresisBand) THEN
    fAlarm16_Timer_LL := 0.0;
    bAlarm16_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm16_Latched_HH := FALSE;
END_IF;
IF bAlarm16_Active_HH OR bAlarm16_Active_H OR bAlarm16_Active_L OR bAlarm16_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* Assemble ISA-18.2 32-Bit Alarm Summary Words *)
dwISA182_AlarmSummary_Word1 := 16#00000000; (* Stands F1 to F4 Forces *)
IF bAlarm01_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000001; END_IF;
IF bAlarm01_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000002; END_IF;
IF bAlarm02_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000010; END_IF;
IF bAlarm02_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000020; END_IF;
IF bAlarm03_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000100; END_IF;
IF bAlarm03_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000200; END_IF;
IF bAlarm04_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00001000; END_IF;
IF bAlarm04_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00002000; END_IF;

dwISA182_AlarmSummary_Word2 := 16#00000000; (* Stands F5 to F7 & Thickness *)
IF bAlarm05_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00000001; END_IF;
IF bAlarm06_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00000010; END_IF;
IF bAlarm07_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00000100; END_IF;
IF bAlarm08_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00001000; END_IF;
IF bAlarm08_Active_LL THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00002000; END_IF;

dwISA182_AlarmSummary_Word3 := 16#00000000; (* Temp, Loopers 1 to 3 *)
IF bAlarm09_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00000001; END_IF;
IF bAlarm10_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00000010; END_IF;
IF bAlarm11_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00000100; END_IF;
IF bAlarm12_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00001000; END_IF;

dwISA182_AlarmSummary_Word4 := 16#00000000; (* Loopers 4 to 6 & Descaler *)
IF bAlarm13_Active_HH THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00000001; END_IF;
IF bAlarm14_Active_HH THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00000010; END_IF;
IF bAlarm15_Active_HH THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00000100; END_IF;
IF bAlarm16_Active_LL THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00001000; END_IF;
(* =================================================================================================== *)
(* PHASE 9: 50-COIL STATISTICAL PROCESS CONTROL (SPC) & 32-BIT BIT-PACKED TELEMETRY REGISTERS          *)
(* Moving Mean, Variance, Cp/Cpk Capability Indices & Industrial SCADA Status Registers                 *)
(* =================================================================================================== *)

(* 1. Rolling 50-Coil Finished Gauge Statistical Process Control *)
IF bCoilCompletionDetected THEN
    arrSPC_CoilHistoryBuffer[nSPC_BufferWriteIndex] := fExitStripThicknessVoted;
    nSPC_BufferWriteIndex := (nSPC_BufferWriteIndex MOD 50) + 1;
    IF nSPC_CoilsLoggedCount < 50 THEN
        nSPC_CoilsLoggedCount := nSPC_CoilsLoggedCount + 1;
    END_IF;

    (* Compute 50-Coil Moving Average Thickness *)
    fSPC_SumThickness := 0.0;
    FOR iLoopVar1 := 1 TO 50 DO
        fSPC_SumThickness := fSPC_SumThickness + arrSPC_CoilHistoryBuffer[iLoopVar1];
    END_FOR;
    fSPC_RunningMeanThickness_mm := fSPC_SumThickness / 50.0;

    (* Compute Sample Standard Deviation in um *)
    fSPC_SumSquaredThickness := 0.0;
    FOR iLoopVar1 := 1 TO 50 DO
        fTempRealCalc1 := arrSPC_CoilHistoryBuffer[iLoopVar1] - fSPC_RunningMeanThickness_mm;
        fSPC_SumSquaredThickness := fSPC_SumSquaredThickness + (fTempRealCalc1 * fTempRealCalc1);
    END_FOR;
    fSPC_RunningStdDev_um := SQRT(MAX(1.0E-6, fSPC_SumSquaredThickness / 49.0)) * 1000.0;

    (* Process Potential Capability Cp *)
    fTempRealCalc2 := MAX(0.0005, fSPC_RunningStdDev_um * 0.001);
    fSPC_ProcessCapability_Cp := (fSPC_UpperSpecLimit_USL - fSPC_LowerSpecLimit_LSL) / (6.0 * fTempRealCalc2);

    (* Realized Performance Capability Cpk *)
    fTempRealCalc3 := (fSPC_UpperSpecLimit_USL - fSPC_RunningMeanThickness_mm) / (3.0 * fTempRealCalc2);
    fTempRealCalc4 := (fSPC_RunningMeanThickness_mm - fSPC_LowerSpecLimit_LSL) / (3.0 * fTempRealCalc2);
    fSPC_ProcessCapability_Cpk := MIN(fTempRealCalc3, fTempRealCalc4);
END_IF;

(* 2. Assemble 32-Bit Telemetry Status Words *)
(* Word 1: PackML State & Safety Interlocks *)
dwMillTelemetryStatus_Word1 := 16#00000000;
dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR (DINT_TO_DWORD(nPackML_CurrentState) AND 16#0000001F);
IF bSIF_SafetySystemHealthy      THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000020; END_IF;
IF bSIF_EmergencyGapTripActive   THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000040; END_IF;
IF bPackML_InExecute             THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000080; END_IF;
IF bPackML_InHolding             THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000100; END_IF;
IF bPackML_InSuspended           THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000200; END_IF;
IF bPackML_InAborted             THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000400; END_IF;
IF bStripThreadingActive         THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000800; END_IF;
IF bStripTailoutActive           THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00001000; END_IF;
IF bAnyCriticalAlarmActive       THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00002000; END_IF;

(* Word 2: Stands F1 to F7 Bite Occupancy *)
dwMillTelemetryStatus_Word2 := 16#00000000;
IF arrStandBiteOccupied[1] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000001; END_IF;
IF arrStandBiteOccupied[2] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000002; END_IF;
IF arrStandBiteOccupied[3] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000004; END_IF;
IF arrStandBiteOccupied[4] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000008; END_IF;
IF arrStandBiteOccupied[5] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000010; END_IF;
IF arrStandBiteOccupied[6] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000020; END_IF;
IF arrStandBiteOccupied[7] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#00000040; END_IF;

(* Word 3: TMR Redundancy Degrade Modes *)
dwMillTelemetryStatus_Word3 := 16#00000000;
dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR (INT_TO_DWORD(nTMR1_Thickness_OperatingDegradeMode) AND 16#00000007);
dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR SHL((INT_TO_DWORD(nTMR2_F4Force_OperatingDegradeMode) AND 16#00000007), 4);
dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR SHL((INT_TO_DWORD(nTMR3_L3Tension_OperatingDegradeMode) AND 16#00000007), 8);
dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR SHL((INT_TO_DWORD(nTMR4_ExitPyrometer_OperatingDegradeMode) AND 16#00000007), 12);

(* Word 4: Quality & Cpk Capability Gate *)
dwMillTelemetryStatus_Word4 := 16#00000000;
IF fSPC_ProcessCapability_Cpk >= 1.33 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000001; END_IF;
IF fSPC_ProcessCapability_Cp  >= 1.67 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000002; END_IF;
IF ABS(fExitStripThicknessError_um) <= 25.0 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000004; END_IF;
IF ABS(fExitStripResidualFlatness_I) <= 10.0 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000008; END_IF;

END_FUNCTION_BLOCK
