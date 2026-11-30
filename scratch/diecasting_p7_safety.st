(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS              *)
(* ==================================================================================================== *)
(* Architectural Requirement: Dual-Channel Equivalent Architecture with Dynamic Cross-Monitoring        *)
(* Safety Subsystems Monitored:                                                                         *)
(*   1. Dual-Channel Emergency Stop Push Button Circuit (E-Stop ChA / ChB)                              *)
(*   2. Operator Front Sliding Safety Door Interlock (ChA / ChB)                                        *)
(*   3. Rear Maintenance Enclosure Interlock Door (ChA / ChB)                                          *)
(*   4. Hydraulic Platen Anti-Drop Mechanical Safety Ratchet Pawl (ChA / ChB)                           *)
(*   5. High-Pressure Nitrogen Accumulator Fast Dump Pilot Valves (ChA / ChB)                           *)
(*   6. Molten Aluminum Pour Hole Splash Guard Interlock (ChA / ChB)                                    *)
(*   7. Hydraulic Core Slide Mechanical Safety Lock Pins (ChA / ChB)                                    *)
(*   8. Gantry Part Extractor Robot Safety Cell Perimeter (ChA / ChB)                                  *)
(* Discrepancy Debounce: T#50ms Discrepancy Fault Timer with Hardware Lockout Latch                     *)
(* ==================================================================================================== *)

IF bAckFault OR bReset THEN
    dwAlarmWord8 := 16#00000000; (* Clear Safety Diagnostic Alarms *)
END_IF;

(* --- Safety Subsystem 1: Master Emergency Stop Dual-Channel Circuit --- *)
tonSafetyEStopDiscrepancy(IN := (bEmergencyStop_ChA <> bEmergencyStop_ChB), PT := T#50MS);
bEStopCircuitsClosed := bEmergencyStop_ChA AND bEmergencyStop_ChB;
IF tonSafetyEStopDiscrepancy.Q THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Bit 0: E-Stop Dual-Channel Discrepancy Fault *)
    bSafetyFaultLatched := TRUE;
END_IF;
IF NOT bEStopCircuitsClosed THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Bit 1: E-Stop Depressed / Circuit Open *)
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- Safety Subsystem 2: Operator Front Sliding Shield Interlock --- *)
tonSafetyFrontDoorDiscrepancy(IN := (bSafetyDoorFront_ChA <> bSafetyDoorFront_ChB), PT := T#50MS);
bFrontDoorClosed := bSafetyDoorFront_ChA AND bSafetyDoorFront_ChB;
IF tonSafetyFrontDoorDiscrepancy.Q THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Bit 2: Front Door Discrepancy Fault *)
    bSafetyFaultLatched := TRUE;
END_IF;
IF NOT bFrontDoorClosed AND NOT bMaintenanceDoorBypass THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; (* Bit 3: Front Door Open During Cycle *)
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- Safety Subsystem 3: Rear Enclosure Maintenance Door Interlock --- *)
tonSafetyRearDoorDiscrepancy(IN := (bSafetyDoorRear_ChA <> bSafetyDoorRear_ChB), PT := T#50MS);
bRearDoorClosed := bSafetyDoorRear_ChA AND bSafetyDoorRear_ChB;
IF tonSafetyRearDoorDiscrepancy.Q THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; (* Bit 4: Rear Door Discrepancy Fault *)
    bSafetyFaultLatched := TRUE;
END_IF;
IF NOT bRearDoorClosed AND NOT bMaintenanceDoorBypass THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000020; (* Bit 5: Rear Door Open Hazard *)
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- Safety Subsystem 4: Moving Platen Anti-Drop Mechanical Drop Bar Ratchet --- *)
tonSafetyDropBarDiscrepancy(IN := (bMechanicalDropBarEngaged_ChA <> bMechanicalDropBarEngaged_ChB), PT := T#50MS);
IF tonSafetyDropBarDiscrepancy.Q THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000040; (* Bit 6: Mechanical Drop Bar Discrepancy *)
    bSafetyFaultLatched := TRUE;
END_IF;
(* During Mold Clamping Fast Close (State 3), Drop Bar Must Be Fully Retracted *)
IF (nFSM_State = 3) AND (bMechanicalDropBarEngaged_ChA OR bMechanicalDropBarEngaged_ChB) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000080; (* Bit 7: Drop Bar Collision Incursion *)
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- Safety Subsystem 5: High-Pressure Nitrogen Accumulator Fast Dump Valves --- *)
tonSafetyDumpValveDiscrepancy(IN := (bAccumulatorDumpClosed_ChA <> bAccumulatorDumpClosed_ChB), PT := T#50MS);
IF tonSafetyDumpValveDiscrepancy.Q THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000100; (* Bit 8: Accumulator Dump Valve Discrepancy *)
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- Safety Subsystem 6: Molten Metal Splash Guard Interlock --- *)
tonSafetySplashGuardDiscrepancy(IN := (bSplashShieldClosed_ChA <> bSplashShieldClosed_ChB), PT := T#50MS);
IF tonSafetySplashGuardDiscrepancy.Q THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000200; (* Bit 9: Splash Guard Discrepancy *)
    bSafetyFaultLatched := TRUE;
END_IF;
IF (nFSM_State >= 6 AND nFSM_State <= 9) AND NOT (bSplashShieldClosed_ChA AND bSplashShieldClosed_ChB) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000400; (* Bit 10: Splash Guard Open During Shot *)
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- Safety Subsystem 7: Hydraulic Core Slide Locking Safety Pins --- *)
IF (bCorePullSlideSafetyPins_ChA <> bCorePullSlideSafetyPins_ChB) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000800; (* Bit 11: Core Safety Pin Discrepancy *)
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- Safety Subsystem 8: Part Extractor Robot Safety Zone Clearing --- *)
IF (bRobotCellInterlockSafe_ChA <> bRobotCellInterlockSafe_ChB) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00001000; (* Bit 12: Robot Zone Discrepancy *)
    bSafetyFaultLatched := TRUE;
END_IF;
IF (nFSM_State >= 3 AND nFSM_State <= 11) AND NOT (bRobotCellInterlockSafe_ChA AND bRobotCellInterlockSafe_ChB) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00002000; (* Bit 13: Robot Incursion into Die Space Hazard *)
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- Master Safety Integrity Latch Evaluation --- *)
IF bReset AND bEStopCircuitsClosed AND bFrontDoorClosed AND bRearDoorClosed AND 
   (bSplashShieldClosed_ChA AND bSplashShieldClosed_ChB) AND 
   (bRobotCellInterlockSafe_ChA AND bRobotCellInterlockSafe_ChB) THEN
    bSafetyFaultLatched := FALSE; (* Safe Reset Condition Satisfied *)
END_IF;

(* Overall Safety Circuit Health Status Output *)
bSafetyCircuitHealthy := NOT bSafetyFaultLatched;

(* Fail-Safe Enactment upon Safety Trip *)
IF NOT bSafetyCircuitHealthy THEN
    bStationFaulted := TRUE;
    nFSM_State := 15; (* Force Transition to State 15: Emergency Safe Abort *)
END_IF;
