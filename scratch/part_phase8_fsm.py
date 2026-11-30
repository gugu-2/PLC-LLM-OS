# scratch/part_phase8_fsm.py

def get_phase8():
    return """(* === PHASE 8: 10-14 STAGE DETERMINISTIC PRODUCTION FINITE STATE MACHINE === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* IN-STATE DWELL TIME ACCUMULATION & FIRST-CYCLE PULSE GENERATION                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
IF iFSM_CurrentState <> iFSM_PreviousState THEN
    bStateFirstCycle   := TRUE;
    rStateStepTime_Sec := 0.00;
ELSE
    bStateFirstCycle   := FALSE;
    rStateStepTime_Sec := rStateStepTime_Sec + rScanCycle_Sec;
END_IF;

iFSM_PreviousState := iFSM_CurrentState;
iCurrentState      := iFSM_CurrentState;

(* Hard Safety Interlock Override: Immediate Abort on Emergency Stop Trip *)
IF bEmergencyStop OR bAlarm_Latched_EmergencyStop OR bAlarm_Latched_SensorTMRFailure OR bAlarm_Latched_MechanicalSeizure THEN
    iFSM_CurrentState := STATE_FAULT_ABORT;
END_IF;

(* Master Sequence Execution State Machine *)
CASE iFSM_CurrentState OF
    0: (* STATE_IDLE: Standby for Cold-Test Cell Part Clamping and Execution Trigger *)
        bTestBusy               := FALSE;
        bTestDone               := FALSE;
        bTestPassed             := FALSE;
        bTestRejected           := FALSE;
        bEmergencyBrakingActive := FALSE;
        rDynoSpeed_Setpoint     := 0.00;
        rOilPump_Supply_Command := 0.00;
        bClutchEngage_SolCmd    := FALSE;
        bOilDump_SolCmd         := FALSE;
        bLeakAirCharge_SolCmd   := FALSE;
        bLeakAirVent_SolCmd     := TRUE;

        IF bExecute AND bPalletClamped_Interlock AND NOT bEmergencyStop THEN
            bTestBusy         := TRUE;
            iFSM_CurrentState := STATE_ENGAGE_COUPLING;
        ELSE
            iFSM_CurrentState := STATE_IDLE;
        END_IF;

    10: (* STATE_ENGAGE_COUPLING: Extend Pneumatic Spline Arbor to Flywheel Ring Gear *)
        bTestBusy            := TRUE;
        bClutchEngage_SolCmd := TRUE;
        rDynoSpeed_Setpoint  := 0.00;

        IF bCouplingEngaged_Interlock AND (rStateStepTime_Sec >= 1.00) THEN
            bQualityGate_CouplingOk := TRUE;
            iFSM_CurrentState       := STATE_OIL_PRIME;
        ELSIF rStateStepTime_Sec > 4.50 THEN
            bQualityGate_CouplingOk  := FALSE;
            sDiagnosticFailureReason := 'FAIL_COUPLING_TIMEOUT_SPLINE_NOT_ENGAGED';
            iFSM_CurrentState        := STATE_FAULT_ABORT;
        ELSE
            iFSM_CurrentState := STATE_ENGAGE_COUPLING;
        END_IF;

    20: (* STATE_OIL_PRIME: Auxiliary Skid Pressurization of Engine Main Gallery *)
        bTestBusy               := TRUE;
        rOilPump_Supply_Command := 3.80; (* Deliver 3.80 bar Pre-Conditioned 80 deg C Synthetic Lubricant [bar] *)
        rDynoSpeed_Setpoint     := 0.00;

        IF (rVoted_OilPressure >= 2.50) AND (rStateStepTime_Sec >= 2.00) THEN
            bQualityGate_OilPrimeOk := TRUE;
            iFSM_CurrentState       := STATE_CRANK_ROTATE_LOW;
        ELSIF rStateStepTime_Sec > 6.00 THEN
            bQualityGate_OilPrimeOk  := FALSE;
            sDiagnosticFailureReason := 'FAIL_OIL_PRIME_PRESSURE_BELOW_MINIMUM';
            iFSM_CurrentState        := STATE_FAULT_ABORT;
        ELSE
            iFSM_CurrentState := STATE_OIL_PRIME;
        END_IF;

    30: (* STATE_CRANK_ROTATE_LOW: Slow Motoring at 150 rpm for Breakaway Torque Validation *)
        bTestBusy           := TRUE;
        rDynoSpeed_Setpoint := 150.00; (* Low-Speed Smooth Motoring Target [rpm] *)

        IF rDynoTorque_Feedback > rEvaluated_BreakawayTorque THEN
            rEvaluated_BreakawayTorque := rDynoTorque_Feedback;
        END_IF;

        IF rStateStepTime_Sec >= 3.50 THEN
            IF (rEvaluated_BreakawayTorque <= 35.00) AND (rDynoTorque_Feedback <= 26.00) THEN
                bQualityGate_BreakawayOk := TRUE;
                iFSM_CurrentState        := STATE_TORSIONAL_VIBRATION_FFT;
            ELSE
                bQualityGate_BreakawayOk := FALSE;
                sDiagnosticFailureReason := 'REJECT_HIGH_BREAKAWAY_STICTION_TORQUE';
                iFSM_CurrentState        := STATE_REJECT_CONTAINMENT;
            END_IF;
        ELSE
            iFSM_CurrentState := STATE_CRANK_ROTATE_LOW;
        END_IF;

    40: (* STATE_TORSIONAL_VIBRATION_FFT: High-Speed 1200 rpm Motoring & Spectral Order Analysis *)
        bTestBusy           := TRUE;
        rDynoSpeed_Setpoint := 1200.00; (* Nominal Diagnostic Test Speed [rpm] *)

        IF rStateStepTime_Sec >= 6.00 THEN
            IF bQualityGate_VibrationFFTOk THEN
                iFSM_CurrentState := STATE_INTAKE_EXHAUST_PRESSURE_PULSE;
            ELSE
                sDiagnosticFailureReason := 'REJECT_TORSIONAL_VIBRATION_SPECTRAL_EXCEEDANCE';
                iFSM_CurrentState        := STATE_REJECT_CONTAINMENT;
            END_IF;
        ELSE
            iFSM_CurrentState := STATE_TORSIONAL_VIBRATION_FFT;
        END_IF;

    50: (* STATE_INTAKE_EXHAUST_PRESSURE_PULSE: Cylinder Compression Sealing & Valve Integrity *)
        bTestBusy           := TRUE;
        rDynoSpeed_Setpoint := 1200.00;

        IF rStateStepTime_Sec >= 4.50 THEN
            IF bQualityGate_CompressionPulseOk THEN
                iFSM_CurrentState := STATE_CAM_PHASING_SWEEP;
            ELSE
                sDiagnosticFailureReason := 'REJECT_CYLINDER_COMPRESSION_PULSE_DEFECT';
                iFSM_CurrentState        := STATE_REJECT_CONTAINMENT;
            END_IF;
        ELSE
            iFSM_CurrentState := STATE_INTAKE_EXHAUST_PRESSURE_PULSE;
        END_IF;

    60: (* STATE_CAM_PHASING_SWEEP: Variable Valve Timing Dynamic Step Slew Response Test *)
        bTestBusy           := TRUE;
        rDynoSpeed_Setpoint := 1200.00;

        IF rStateStepTime_Sec >= 4.00 THEN
            IF bQualityGate_CamSweepOk THEN
                iFSM_CurrentState := STATE_LEAK_DECAY_EVAL;
            ELSE
                sDiagnosticFailureReason := 'REJECT_VARIABLE_VALVE_TIMING_SLEW_FAILURE';
                iFSM_CurrentState        := STATE_REJECT_CONTAINMENT;
            END_IF;
        ELSE
            iFSM_CurrentState := STATE_CAM_PHASING_SWEEP;
        END_IF;

    70: (* STATE_LEAK_DECAY_EVAL: Sub-Atmospheric / Dry Air Differential Crankcase Leak Decay *)
        bTestBusy           := TRUE;
        rDynoSpeed_Setpoint := 0.00; (* Bring Cranktrain to Rest for Cavity Air Decay [rpm] *)

        IF (rStateStepTime_Sec >= 4.00) AND bLeakBufferFilled THEN
            IF bQualityGate_LeakDecayOk THEN
                iFSM_CurrentState := STATE_SPEED_RAMPDOWN;
            ELSE
                sDiagnosticFailureReason := 'REJECT_CRANKCASE_PRESSURE_DECAY_FLOW_EXCEEDANCE';
                iFSM_CurrentState        := STATE_REJECT_CONTAINMENT;
            END_IF;
        ELSE
            iFSM_CurrentState := STATE_LEAK_DECAY_EVAL;
        END_IF;

    80: (* STATE_SPEED_RAMPDOWN: Controlled Smooth Deceleration to Standby Parking Angle *)
        bTestBusy           := TRUE;
        rDynoSpeed_Setpoint := 0.00;

        IF (ABS(rDynoSpeed_Feedback) <= 2.00) AND (rStateStepTime_Sec >= 2.00) THEN
            iFSM_CurrentState := STATE_DISENGAGE;
        ELSE
            iFSM_CurrentState := STATE_SPEED_RAMPDOWN;
        END_IF;

    90: (* STATE_DISENGAGE: Retract Splined Flywheel Coupling & Drain Auxiliary Lubricant *)
        bTestBusy               := TRUE;
        bClutchEngage_SolCmd    := FALSE;
        rOilPump_Supply_Command := 0.00;
        bOilDump_SolCmd         := TRUE; (* Actuate Quick-Drain Hydraulic Scavenge Valve [bool] *)
        rDynoSpeed_Setpoint     := 0.00;

        IF NOT bCouplingEngaged_Interlock AND (rStateStepTime_Sec >= 1.50) THEN
            IF bQualityGate_CouplingOk AND bQualityGate_OilPrimeOk AND bQualityGate_BreakawayOk
               AND bQualityGate_VibrationFFTOk AND bQualityGate_CompressionPulseOk
               AND bQualityGate_CamSweepOk AND bQualityGate_LeakDecayOk THEN
                iFSM_CurrentState := STATE_PASS_TICKET;
            ELSE
                iFSM_CurrentState := STATE_REJECT_CONTAINMENT;
            END_IF;
        ELSE
            iFSM_CurrentState := STATE_DISENGAGE;
        END_IF;

    100: (* STATE_PASS_TICKET: 100% Quality Assurance Pass Cleared for Downstream Assembly *)
        bTestBusy                := FALSE;
        bTestDone                := TRUE;
        bTestPassed              := TRUE;
        bTestRejected            := FALSE;
        bOilDump_SolCmd          := FALSE;
        sDiagnosticFailureReason := 'QUALIFIED_PASS_ZERO_DEFECT_CONFIRMED';

        IF NOT bExecute THEN
            iFSM_CurrentState := STATE_IDLE;
        ELSE
            iFSM_CurrentState := STATE_PASS_TICKET;
        END_IF;

    110: (* STATE_REJECT_CONTAINMENT: Divert Defective Engine Block to Quality Quarantine Spur *)
        bTestBusy               := FALSE;
        bTestDone               := TRUE;
        bTestPassed             := FALSE;
        bTestRejected           := TRUE;
        bClutchEngage_SolCmd    := FALSE;
        rOilPump_Supply_Command := 0.00;
        bOilDump_SolCmd         := TRUE;

        IF NOT bExecute THEN
            iFSM_CurrentState := STATE_IDLE;
        ELSE
            iFSM_CurrentState := STATE_REJECT_CONTAINMENT;
        END_IF;

    120: (* STATE_FAULT_ABORT: Hard E-Stop / Critical Mechanical Seizure Safe Shutoff *)
        bTestBusy               := FALSE;
        bTestDone               := TRUE;
        bTestPassed             := FALSE;
        bTestRejected           := TRUE;
        bEmergencyBrakingActive := TRUE;
        rDynoSpeed_Setpoint     := 0.00;
        bClutchEngage_SolCmd    := FALSE;
        rOilPump_Supply_Command := 0.00;
        bOilDump_SolCmd         := TRUE;
        bLeakAirCharge_SolCmd   := FALSE;
        bLeakAirVent_SolCmd     := TRUE;

        IF bResetAlarms AND NOT bEmergencyStop THEN
            bEmergencyBrakingActive := FALSE;
            iFSM_CurrentState       := STATE_IDLE;
        ELSE
            iFSM_CurrentState := STATE_FAULT_ABORT;
        END_IF;

    ELSE
        iFSM_CurrentState := STATE_IDLE;
END_CASE;
"""
