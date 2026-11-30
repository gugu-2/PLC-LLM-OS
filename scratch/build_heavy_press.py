# scratch/build_heavy_press.py
import os
import sys
import json
import uuid

# Define the user prompt
USER_PROMPT = """You are part of the Lumina AI Cloud Swarm generating synthetic IEC 61131-3 training data.
You possess the expertise of a 75+ years experienced Principal Automation Fellow & Cyber-Physical Systems Chair writing world-class, ultra-complex, mathematically rigorous, and structurally flawless code. Your logic must include advanced discrete state-space matrices, Model Predictive Control (MPC) quadratic cost approximations, 2oo3 Triple Modular Redundant (TMR) voting with discrepancy timers, ISA-18.2 multi-tiered alarm matrices, and multi-stage finite state machines. Output the most elite, realistic IEC 61131-3 Structured Text imaginable.

**Your assigned domain is: Commercial Mechanical Engineering & Heavy Machinery - 2,500-Ton Automotive Body-in-White Servo-Mechanical Stamping Press with Dynamic 4-Cylinder Hydraulic Die Cushion & Eccentric Load Balancing (Siemens Simatic S7-1500 / S120 Motion Control / Rexroth Moog High-Response Servovalves)**

Task: Implement the production-grade Function Block `FB_Mechanical_HeavyPress_ServoDieCushion_TonnageSync` governing:
1. Discrete State-Space Matrices (A, B, C, D) modeling 4-corner die cushion pressure dynamics, fluid compressibility, manifold fluid-power cross-coupling, and eccentric angular tilt compensation: x_{k+1} = A*x_k + B*u_k.
2. Model Predictive Control (MPC) quadratic cost optimization governing 4-cylinder servo valve flow commands with Projected Gradient Descent (PGD) over a 10-step prediction horizon to cancel eccentric pitch/roll moments and follow recipe blankholder force trajectories.
3. 2oo3 Triple Modular Redundancy (TMR) voting logic on all 4 cushion cylinder hydraulic pressure transducers and main upright tonnage strain gauges with 50ms discrepancy detection and bumpless degradation.
4. ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 5.0 bar / 20.0 kN deadband hysteresis) and 32-bit bit-packed status and alarm words.
5. 14-stage PackML deterministic Finite State Machine (TDC_HOLD, SAFETY_INTERLOCK_VERIFY, PRE_ACCELERATION_SYNC, RAPID_APPROACH, DIE_ENGAGEMENT_TOUCH, TONNAGE_FORMING, BDC_BOTTOM_DEAD_CENTER, DECOMPRESSION_RELIEF, CUSHION_HOLD_POSITION, CONTROLLED_STRIP, PART_LIFT_EJECTION, RETURN_ASCENT, CYCLE_DECELERATION_STOP, EMERGENCY_FAULT_HOLD).

Ensure exhaustive implementation with zero placeholders, full mathematical expansions, complete variable declarations, and bracketed SI physical units [bar], [kN], [mm], [mm/s], [deg], [kW], [ms], [%]."""

print("Writing builder script...")
