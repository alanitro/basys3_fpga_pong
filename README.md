# Basys 3 FPGA Pong

A simple Pong game implemented in **VHDL** for the **Digilent Basys 3 FPGA board**.

The project uses the Basys 3's onboard VGA output to display a 640x480 Pong game on a monitor. The game includes two paddles, a moving ball, wall collision, paddle collision, scoring, and reset control.

## Features

* 640x480 VGA output at approximately 60 Hz
* Two-player Pong gameplay
* Button-controlled paddles
* Ball movement and collision detection
* Paddle collision
* Top and bottom wall bounce
* Score tracking
* Simple VGA renderer with:
  * Black background
  * Orange paddles
  * Orange ball

## Hardware Required

* Digilent Basys 3 FPGA board
* VGA cable
* VGA-compatible monitor

If your monitor only supports HDMI, use a VGA-to-HDMI converter.

## Controls

| Button | Function          |
| ------ | ----------------- |
| BTNU   | Left paddle up    |
| BTNL   | Left paddle down  |
| BTNR   | Right paddle up   |
| BTND   | Right paddle down |
| BTNC   | Reset game        |


## Build Instructions

1. Open Vivado.
2. Create a new RTL project.
3. Select the Basys 3 FPGA board.
4. Add the VHDL source files from the `source/` directory.
5. Add the constraints file from the `constraints/` directory.
6. Set `pong` as the top module.
7. Run synthesis.
8. Run implementation.
9. Generate the bitstream.
10. Program the Basys 3 board.


## Expected Output

When the FPGA is programmed successfully, the VGA monitor should show:

* A black background
* A orange left paddle
* A orange right paddle
* A orange moving ball


## Optional TODOs

* Add proper seven-segment style score digits on the VGA screen
* Add AI opponent mode
* Add start screen
* Add game-over screen
* Add sound using PWM
* Add ball speed increase after each paddle hit
* Add paddle hit angle based on where the ball contacts the paddle
* Add switch-selectable difficulty
* Add single-player mode
* Add colour themes
* UART terminal control
