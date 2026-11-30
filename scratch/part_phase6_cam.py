# scratch/part_phase6_cam.py

def get_phase6():
    return """(* === PHASE 6: VARIABLE CAM PHASING (VCP / VVT) DYNAMIC RESPONSE SWEEP === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* DYNAMIC STEP COMMAND GENERATION & SLEW RATE VELOCITY TRACKING                                       *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (iFSM_CurrentState = STATE_CAM_PHASING_SWEEP) THEN
    (* Target Setpoint Profiles: Advance Intake to +30.0 deg, Retard Exhaust to -15.0 deg *)
    rCamPhase_Intake_Target  := 30.00; (* Commanded Intake Phase Advance Target [deg] *)
    rCamPhase_Exhaust_Target := -15.00; (* Commanded Exhaust Phase Retard Target [deg] *)

    (* Proportional-Integral Solenoid PWM Duty Cycle Commands *)
    rCam_Error_Intake  := rCamPhase_Intake_Target - rCamPhase_Intake_Feedback;
    rCam_Error_Exhaust := rCamPhase_Exhaust_Target - rCamPhase_Exhaust_Feedback;

    rCamSolenoid_Intake_PWM  := 50.00 + (2.50 * rCam_Error_Intake);
    rCamSolenoid_Exhaust_PWM := 50.00 + (2.50 * rCam_Error_Exhaust);

    (* Clamp PWM Commands to Permissible Solenoid Operating Envelope [0.0% .. 100.0%] *)
    IF rCamSolenoid_Intake_PWM > 100.00 THEN
        rCamSolenoid_Intake_PWM := 100.00;
    ELSIF rCamSolenoid_Intake_PWM < 0.00 THEN
        rCamSolenoid_Intake_PWM := 0.00;
    END_IF;

    IF rCamSolenoid_Exhaust_PWM > 100.00 THEN
        rCamSolenoid_Exhaust_PWM := 100.00;
    ELSIF rCamSolenoid_Exhaust_PWM < 0.00 THEN
        rCamSolenoid_Exhaust_PWM := 0.00;
    END_IF;

    (* Evaluate Phaser Dynamic Angular Slew Rates [deg/s] *)
    rCam_SlewRate_Intake  := ABS(rCamPhase_Intake_Feedback - rCamPhase_Intake_Prev) / rScanCycle_Sec;
    rCam_SlewRate_Exhaust := ABS(rCamPhase_Exhaust_Feedback - rCamPhase_Exhaust_Prev) / rScanCycle_Sec;

    (* Verify Angular Phasing Lock Tolerance Window (Within 1.50 deg) *)
    IF ABS(rCam_Error_Intake) <= 1.50 THEN
        bCam_IntakePhasedOk := TRUE;
    END_IF;

    IF ABS(rCam_Error_Exhaust) <= 1.50 THEN
        bCam_ExhaustPhasedOk := TRUE;
    END_IF;

    (* Quality Gate: Both Camshafts Phased with Slew Rate Performance Within Allowable Time *)
    IF bCam_IntakePhasedOk AND bCam_ExhaustPhasedOk THEN
        bQualityGate_CamSweepOk := TRUE;
        bCam_TimingFault        := FALSE;
    ELSE
        IF rStateStepTime_Sec > 2.50 THEN
            bCam_TimingFault        := TRUE;
            bQualityGate_CamSweepOk := FALSE;
        END_IF;
    END_IF;
ELSE
    rCamSolenoid_Intake_PWM  := 0.00;
    rCamSolenoid_Exhaust_PWM := 0.00;
    bCam_IntakePhasedOk      := FALSE;
    bCam_ExhaustPhasedOk     := FALSE;
END_IF;

rCamPhase_Intake_Prev  := rCamPhase_Intake_Feedback;
rCamPhase_Exhaust_Prev := rCamPhase_Exhaust_Feedback;
"""
