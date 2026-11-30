# scratch/part_phase10_status.py

def get_phase10():
    return """(* === PHASE 10: 32-BIT BIT-PACKED STATUS WORDS & SERIALIZATION RECORD ENCODING === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* TELEMETRY WORD 1: PACKML MACHINE OPERATIONAL STATE & SEQUENCE MODES (dwStatusWord_PackML)            *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord_PackML := 16#0000_0000;

IF iFSM_CurrentState = STATE_IDLE THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0001;
END_IF;
IF iFSM_CurrentState = STATE_ENGAGE_COUPLING THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0002;
END_IF;
IF iFSM_CurrentState = STATE_OIL_PRIME THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0004;
END_IF;
IF iFSM_CurrentState = STATE_CRANK_ROTATE_LOW THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0008;
END_IF;
IF iFSM_CurrentState = STATE_TORSIONAL_VIBRATION_FFT THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0010;
END_IF;
IF iFSM_CurrentState = STATE_INTAKE_EXHAUST_PRESSURE_PULSE THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0020;
END_IF;
IF iFSM_CurrentState = STATE_CAM_PHASING_SWEEP THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0040;
END_IF;
IF iFSM_CurrentState = STATE_LEAK_DECAY_EVAL THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0080;
END_IF;
IF iFSM_CurrentState = STATE_SPEED_RAMPDOWN THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0100;
END_IF;
IF iFSM_CurrentState = STATE_DISENGAGE THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0200;
END_IF;
IF iFSM_CurrentState = STATE_PASS_TICKET THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0400;
END_IF;
IF iFSM_CurrentState = STATE_REJECT_CONTAINMENT THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_0800;
END_IF;
IF iFSM_CurrentState = STATE_FAULT_ABORT THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0000_1000;
END_IF;

IF bExecute THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0001_0000;
END_IF;
IF bManualMode THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0002_0000;
END_IF;
IF bTestBusy THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0004_0000;
END_IF;
IF bTestDone THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0008_0000;
END_IF;
IF bTestPassed THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0010_0000;
END_IF;
IF bTestRejected THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0020_0000;
END_IF;
IF bEmergencyBrakingActive THEN
    dwStatusWord_PackML := dwStatusWord_PackML OR 16#0040_0000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TELEMETRY WORD 2: 2oo3 TMR SENSOR HEALTH & DEGRADATION MODES (dwStatusWord_Sensors)                 *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord_Sensors := 16#0000_0000;

IF bVib_Fault_A THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0001;
END_IF;
IF bVib_Fault_B THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0002;
END_IF;
IF bVib_Fault_C THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0004;
END_IF;
IF bVib_Degraded_1oo2 THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0008;
END_IF;
IF bVib_Degraded_1oo1 THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0010;
END_IF;
IF bVib_AllFaulted THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0020;
END_IF;

IF bOil_Fault_A THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0100;
END_IF;
IF bOil_Fault_B THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0200;
END_IF;
IF bOil_Fault_C THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0400;
END_IF;
IF bOil_Degraded_1oo2 THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_0800;
END_IF;
IF bOil_Degraded_1oo1 THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_1000;
END_IF;
IF bOil_AllFaulted THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0000_2000;
END_IF;

IF bPalletClamped_Interlock THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0001_0000;
END_IF;
IF bCouplingEngaged_Interlock THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0002_0000;
END_IF;
IF bOilDockingCoupled_Interlock THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0004_0000;
END_IF;
IF bVibBufferFull THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0100_0000;
END_IF;
IF bLeakBufferFilled THEN
    dwStatusWord_Sensors := dwStatusWord_Sensors OR 16#0200_0000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TELEMETRY WORD 3: QUALITY GATE CERTIFICATION PASS / FAIL FLAGS (dwStatusWord_QualityGate)            *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord_QualityGate := 16#0000_0000;

IF bQualityGate_CouplingOk THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0001;
END_IF;
IF bQualityGate_OilPrimeOk THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0002;
END_IF;
IF bQualityGate_BreakawayOk THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0004;
END_IF;
IF bQualityGate_DynamicFrictionOk THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0008;
END_IF;
IF bQualityGate_VibrationFFTOk THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0010;
END_IF;
IF bQualityGate_CompressionPulseOk THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0020;
END_IF;
IF bQualityGate_CamSweepOk THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0040;
END_IF;
IF bQualityGate_LeakDecayOk THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0080;
END_IF;

IF Order_DefectFlags[0] THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0100;
END_IF;
IF Order_DefectFlags[1] THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0200;
END_IF;
IF Order_DefectFlags[2] THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0400;
END_IF;
IF Order_DefectFlags[3] THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_0800;
END_IF;
IF Order_DefectFlags[4] THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_1000;
END_IF;
IF Order_DefectFlags[5] THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_2000;
END_IF;
IF Order_DefectFlags[6] THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_4000;
END_IF;
IF Order_DefectFlags[7] THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0000_8000;
END_IF;

IF bCyl1_LeakFault THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0001_0000;
END_IF;
IF bCyl2_LeakFault THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0002_0000;
END_IF;
IF bCyl3_LeakFault THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0004_0000;
END_IF;
IF bCyl4_LeakFault THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0008_0000;
END_IF;
IF bCompression_ImbalanceFault THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0010_0000;
END_IF;
IF bCam_TimingFault THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#0100_0000;
END_IF;
IF bLeak_RejectFault THEN
    dwStatusWord_QualityGate := dwStatusWord_QualityGate OR 16#1000_0000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TELEMETRY WORD 4: ANSI/ISA-18.2 MULTI-TIER ACTIVE ALARM STATUS (dwStatusWord_ISA18_2_Alarms)         *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord_ISA18_2_Alarms := 16#0000_0000;

IF bAlarm_Latched_Oil_LL THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0001;
END_IF;
IF bAlarm_Latched_Oil_L THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0002;
END_IF;
IF bAlarm_Latched_Oil_H THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0004;
END_IF;
IF bAlarm_Latched_Oil_HH THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0008;
END_IF;

IF bAlarm_Latched_Torque_LL THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0010;
END_IF;
IF bAlarm_Latched_Torque_L THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0020;
END_IF;
IF bAlarm_Latched_Torque_H THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0040;
END_IF;
IF bAlarm_Latched_Torque_HH THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0080;
END_IF;

IF bAlarm_Latched_Vib_H THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0100;
END_IF;
IF bAlarm_Latched_Vib_HH THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0200;
END_IF;
IF bAlarm_Latched_Leak_H THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0400;
END_IF;
IF bAlarm_Latched_Leak_HH THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_0800;
END_IF;
IF bAlarm_Latched_EmergencyStop THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_1000;
END_IF;
IF bAlarm_Latched_SensorTMRFailure THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_2000;
END_IF;
IF bAlarm_Latched_MechanicalSeizure THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#0000_4000;
END_IF;
IF bAlarmActive THEN
    dwStatusWord_ISA18_2_Alarms := dwStatusWord_ISA18_2_Alarms OR 16#8000_0000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* BENCH EXECUTION LIFECYCLE METRICS                                                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bTestBusy THEN
    rCycleTime_Elapsed_Sec := rCycleTime_Elapsed_Sec + rScanCycle_Sec;
ELSIF (iFSM_CurrentState = STATE_IDLE) THEN
    rCycleTime_Elapsed_Sec := 0.00;
END_IF;

END_FUNCTION_BLOCK
"""
