# FPGA Moon Lander

A hardware-implemented Moon Lander game built entirely in SystemVerilog. This project demonstrates a complete digital design with real-time physics simulation, state management, and display control running on FPGA hardware.

## Overview

The Moon Lander game simulates a lunar landing scenario where the player must control a spacecraft's descent. The game tracks altitude, velocity, and fuel consumption in real-time, with physics-based calculations for gravity, thrust, and collision detection.

## Features

- **Real-time Physics Simulation**: BCD-based arithmetic for altitude, velocity, and fuel calculations
- **Thrust Control**: Adjustable thrust levels (0-15) via pushbutton inputs
- **Collision Detection**: Distinguishes between safe landings and crashes based on velocity thresholds
- **Multi-mode Display**: Toggle between displaying altitude (ALT), velocity (VEL), fuel (GAS), and thrust (THR) values
- **Visual Feedback**: LED indicators for landing (green) and crash (red) states
- **7-Segment Display**: Real-time numeric display with leading zero suppression
- **Synchronous Design**: Fully synchronous SystemVerilog implementation with proper clock domains

## Architecture

The design is organized into modular components:

### Core Modules

- **`top.sv`**: Top-level module connecting game to FPGA I/O ports
- **`lunarlander.sv`**: Main game controller integrating all subsystems
- **`ll_control.sv`**: Game state controller (landing/crash detection, write enable logic)
- **`ll_alu.sv`**: Arithmetic logic unit for physics calculations
- **`ll_memory.sv`**: State storage (altitude, velocity, fuel, thrust registers)
- **`ll_display.sv`**: Display controller for 7-segment outputs and LEDs

### Supporting Modules

- **`arithmetic.sv`**: BCD arithmetic units (full adders, BCD adders/subtractors, nine's complement)
- **`display.sv`**: 7-segment decoder
- **`clock_psc.sv`**: Clock prescaler for game timing
- **`keysync.sv`**: Pushbutton synchronizer with metastability protection

## Game Mechanics

### Initial Conditions
- **Altitude**: 4500 (BCD)
- **Velocity**: 0
- **Fuel**: 800 (BCD)
- **Thrust**: 5 (default)

### Physics
- **Gravity**: Constant downward acceleration (5 units per cycle)
- **Thrust**: User-controlled upward acceleration (0-15 units)
- **Fuel Consumption**: Thrust value is subtracted from fuel each cycle
- **Velocity Update**: `velocity = velocity - gravity + thrust` (if fuel available)
- **Altitude Update**: `altitude = altitude + velocity`

### Game States
- **Active**: Game continues, memory updates enabled
- **Landed**: Altitude reaches zero with safe velocity (< -30 threshold)
- **Crashed**: Altitude reaches zero with excessive velocity (≥ -30 threshold)

### Controls
- **Keys 0-15**: Set thrust value (0-15)
- **Keys 16-19**: Switch display mode (ALT, VEL, GAS, THR)

## Display Modes

The 7-segment display shows different information based on the selected mode:

- **ALT**: Current altitude
- **VEL**: Current velocity (negative values shown with minus sign)
- **GAS**: Remaining fuel
- **THR**: Current thrust setting

## Technical Details

### Number Representation
- All values use **BCD (Binary Coded Decimal)** format
- Negative numbers use **ten's complement** representation
- 16-bit values represent 4-digit BCD numbers

### Clock Domains
- **100Hz Clock**: Main system clock for key synchronization
- **Game Clock**: Prescaled clock (100Hz / 25 = 4Hz) for physics updates
- **Key Clock**: Synchronized strobe from pushbutton inputs

### Synchronization
- Two-stage synchronizer prevents metastability in key inputs
- Proper clock domain crossing for display updates

## File Structure

```
.
├── top.sv              # Top-level FPGA interface
├── lunarlander.sv      # Main game module
├── ll_control.sv       # Game state control
├── ll_alu.sv           # Physics calculations
├── ll_memory.sv        # State storage
├── ll_display.sv       # Display controller
├── arithmetic.sv       # BCD arithmetic units
├── display.sv          # 7-segment decoder
├── clock_psc.sv        # Clock prescaler
├── keysync.sv          # Key synchronizer
└── README.md           # This file
```

## Implementation Notes

- All modules use `default_nettype none` for strict type checking
- Fully synchronous design with proper reset handling
- Modular architecture for maintainability and testability
- BCD arithmetic ensures correct decimal display without conversion

## Verification

The design has been verified using:
- SystemVerilog simulation
- FPGA hardware testing
- Functional verification of all game states

## Tools

- **HDL**: SystemVerilog
- **Simulation**: Verilator (or similar)
- **Synthesis**: FPGA synthesis tools (Vivado, Quartus, etc.)
- **Target**: FPGA development board

## Author

This project demonstrates proficiency in:
- Digital design principles
- SystemVerilog HDL
- FPGA implementation
- State machine design
- Clock domain management
- BCD arithmetic

---

*Built with attention to clean code, modular design, and hardware efficiency.*
