"""Shared specification and variable naming helpers for FB_Electronics_SPI_DualLane_MoirePhaseProfilometry."""

FB_NAME = "FB_Electronics_SPI_DualLane_MoirePhaseProfilometry"

STATE_NAMES = [
    "LREAL"
]

# 8-state cyber-physical vector indices:
# 0: X_PosErr [um]       - Gantry X-axis position tracking error
# 1: X_Vel    [mm/s]     - Gantry X-axis velocity
# 2: Y_PosErr [um]       - Gantry Y-axis position tracking error
# 3: Y_Vel    [mm/s]     - Gantry Y-axis velocity
# 4: Z_Pos    [um]       - Piezo/VCM Z-focus stage position
# 5: Z_Vel    [mm/s]     - Piezo/VCM Z-focus stage velocity
# 6: OptThermalDrift [um]- Optical head granite/lens thermal Z drift
# 7: DlpFlux  [mW/cm2]   - DLP projector radiometric optical flux

STATES_DESC = [
    ("x0_GantryX_Err", "um", "Gantry X-axis position tracking error"),
    ("x1_GantryX_Vel", "mm/s", "Gantry X-axis scan velocity"),
    ("x2_GantryY_Err", "um", "Gantry Y-axis position tracking error"),
    ("x3_GantryY_Vel", "mm/s", "Gantry Y-axis scan velocity"),
    ("x4_ZStage_Pos", "um", "Piezo-VCM Z-focus stage relative displacement"),
    ("x5_ZStage_Vel", "mm/s", "Piezo-VCM Z-focus stage vertical velocity"),
    ("x6_OptThermDrift", "um", "Optical bridge thermal Z-expansion drift"),
    ("x7_DlpFlux", "mW/cm2", "DLP multi-frequency illuminator radiometric flux"),
]

INPUTS_DESC = [
    ("u0_GantryX_ForceCmd", "N", "Gantry X linear motor force command"),
    ("u1_GantryX_FF_Vel", "mm/s", "Gantry X velocity feedforward trim"),
    ("u2_GantryY_ForceCmd", "N", "Gantry Y linear motor force command"),
    ("u3_GantryY_FF_Vel", "mm/s", "Gantry Y velocity feedforward trim"),
    ("u4_ZStage_PiezoCmd", "um", "Piezo Z-stage fast focus command"),
    ("u5_ZStage_VcmForce", "N", "Voice-coil Z-stage coarse thrust command"),
    ("u6_OptCoolingTrim", "W", "Optical head thermoelectric Peltier cooling trim"),
    ("u7_DlpLedDrive", "A", "DLP blue/cyan LED driver current setpoint"),
]

# 4 2oo3 TMR Sensor Triads
TMR_TRIADS = [
    ("ZRef", "um", "Laser Interferometer Optical Z-Reference", 2.5, -500.0, 500.0, 0.0, 150.0),
    ("Vac", "bar", "PCB Vacuum Hold-Down Manifold Pressure", 0.06, -1.0, 0.2, -0.75, 200.0),
    ("DlpFlux", "mW/cm2", "DLP Optical Flux Radiometer", 18.0, 0.0, 800.0, 420.0, 120.0),
    ("ChamberTemp", "deg C", "Inspection Chamber Air Thermal Sensor", 0.6, 10.0, 55.0, 23.0, 500.0),
]

# 17-State PackML FSM Enumerations
PACKML_STATES = [
    (0, "STOPPED", "Machine stopped safely with drives disabled"),
    (1, "RESETTING", "Homing gantries, clearing inspection buffers, verifying air/vacuum"),
    (2, "IDLE", "All axes homed and ready awaiting dual-lane PCB arrival"),
    (3, "STARTING", "Pre-charging DLP LEDs, stabilizing CoaXPress link, locking clamps"),
    (4, "EXECUTE", "Active dual-lane Moire 3D SPI scanning and closed-loop printer feedback"),
    (5, "COMPLETING", "Finalizing FOV phase unwrapping, SPC update, and board release"),
    (6, "COMPLETE", "Inspection cycle complete awaiting downstream SMEMA/Hermes clearance"),
    (7, "HOLDING", "Controlled deceleration of gantry and pause of DLP strobe trigger"),
    (8, "HELD", "Inspection paused safely with board clamped and Z-stage parked"),
    (9, "UNHOLDING", "Re-verifying warp plane and resuming FOV scan queue"),
    (10, "SUSPENDING", "Suspending scan due to downstream printer/conveyor starvation or block"),
    (11, "SUSPENDED", "Waiting in low-power DLP standby until lane flow resumes"),
    (12, "UNSUSPENDING", "Re-synchronizing camera frame trigger and resuming lane scan"),
    (13, "STOPPING", "Controlled ramp-down, releasing PCB clamps, parking gantry at home"),
    (14, "ABORTING", "Immediate STO torque removal and emergency pneumatic clamp bleed"),
    (15, "ABORTED", "Safe-state latched following E-Stop, guard breach, or Cat-4 fault"),
    (16, "CLEARING", "Verifying dual-channel safety reset and clearing latched fault registers"),
]

# 24 ISA-18.2 Alarms (Name, SourceDesc, Unit, Priority, HH, H, L, LL, Deadband, Debounce_ms)
ISA_ALARMS = [
    ("Alm01_GantryXErr", "Gantry X Tracking Error", "um", 2, 15.0, 8.0, -8.0, -15.0, 1.0, 40),
    ("Alm02_GantryYErr", "Gantry Y Tracking Error", "um", 2, 15.0, 8.0, -8.0, -15.0, 1.0, 40),
    ("Alm03_ZStageErr", "Piezo Z-Stage Tracking Error", "um", 2, 12.0, 5.0, -5.0, -12.0, 0.5, 30),
    ("Alm04_PcbWarpMax", "PCB Maximum Bow and Twist Warp", "um", 2, 850.0, 550.0, -550.0, -850.0, 25.0, 100),
    ("Alm05_DlpFlux", "DLP Optical Projection Flux", "mW/cm2", 2, 680.0, 580.0, 280.0, 180.0, 10.0, 150),
    ("Alm06_DlpLedTempN", "DLP North Projector LED Temp", "deg C", 2, 75.0, 65.0, 15.0, 5.0, 2.0, 500),
    ("Alm07_DlpLedTempE", "DLP East Projector LED Temp", "deg C", 2, 75.0, 65.0, 15.0, 5.0, 2.0, 500),
    ("Alm08_DlpLedTempS", "DLP South Projector LED Temp", "deg C", 2, 75.0, 65.0, 15.0, 5.0, 2.0, 500),
    ("Alm09_DlpLedTempW", "DLP West Projector LED Temp", "deg C", 2, 75.0, 65.0, 15.0, 5.0, 2.0, 500),
    ("Alm10_CamTemp", "25MP CoaXPress CMOS Sensor Temp", "deg C", 2, 68.0, 58.0, 15.0, 8.0, 1.5, 500),
    ("Alm11_CamFps", "CoaXPress Camera Frame Rate", "fps", 3, 95.0, 88.0, 72.0, 55.0, 2.0, 100),
    ("Alm12_FringeContrast", "Moire Fringe Modulation Contrast", "%", 2, 99.5, 96.0, 38.0, 22.0, 2.5, 80),
    ("Alm13_VacPress", "PCB Vacuum Hold-Down Pressure", "bar", 1, -0.15, -0.35, -0.92, -0.98, 0.03, 120),
    ("Alm14_L1ClampPress", "Lane 1 Pneumatic Side Clamp Pressure", "bar", 2, 6.8, 6.2, 3.8, 3.0, 0.2, 150),
    ("Alm15_L2ClampPress", "Lane 2 Pneumatic Side Clamp Pressure", "bar", 2, 6.8, 6.2, 3.8, 3.0, 0.2, 150),
    ("Alm16_ChamberTemp", "Inspection Chamber Thermal Stability", "deg C", 3, 30.0, 26.5, 19.5, 16.0, 0.4, 1000),
    ("Alm17_OptThermDrift", "Optical Bridge Thermal Z-Drift", "um", 3, 18.0, 10.0, -10.0, -18.0, 1.0, 500),
    ("Alm18_PasteVolMean", "Mean Solder Paste Volume", "%", 2, 155.0, 130.0, 70.0, 50.0, 3.0, 50),
    ("Alm19_PasteHgtMean", "Mean Solder Paste Height", "um", 2, 185.0, 155.0, 85.0, 65.0, 3.0, 50),
    ("Alm20_PasteOffX", "Solder Paste Mean X Registration", "um", 2, 45.0, 25.0, -25.0, -45.0, 2.0, 50),
    ("Alm21_PasteOffY", "Solder Paste Mean Y Registration", "um", 2, 45.0, 25.0, -25.0, -45.0, 2.0, 50),
    ("Alm22_SpcCpkVol", "Rolling 50-Panel Volume Cpk", "cnt", 2, 9.9, 9.5, 1.33, 1.00, 0.05, 100),
    ("Alm23_PrinterCorrX", "Printer Closed-Loop X Correction", "um", 3, 120.0, 85.0, -85.0, -120.0, 5.0, 200),
    ("Alm24_CxpBandwidth", "CoaXPress CXP-12 Link Throughput", "Gbps", 3, 52.0, 50.0, 38.0, 28.0, 1.0, 100),
]
