# Project Firmware Notes
This file captures project-specific context that is too narrow for the
firmware-development skill to track. It is not a coding standard and
does not define engineering discipline — the firmware-development skill
owns that. When this file and the skill conflict on any matter of code
style, patterns, or engineering practice, defer to the skill.

## Project Overview
<!-- What this firmware does, in one or two plain sentences. -->
## Target Hardware
<!-- Chip family and core:  e.g. STM32L552ZE, Arm Cortex-M33        -->
<!-- Dev board if applicable:  e.g. NUCLEO-L552ZE-Q                 -->
<!-- Any external hardware the firmware depends on                  -->
## Toolchain
<!-- Compiler and version:  e.g. arm-none-eabi-gcc 13.2             -->
<!-- Build system / IDE:  e.g. STM32CubeIDE, CMake, Make            -->
<!-- Flash tool:  e.g. STM32CubeProgrammer, OpenOCD                 -->
<!-- Build command or entry point:                                  -->
## Clock Configuration
<!-- System clock frequency and source                              -->
<!-- Peripheral clock frequencies that firmware depends on          -->
<!-- e.g. UART2 input clock: 16 MHz (HSI, no prescaler)             -->
## Pin and Peripheral Map
<!-- Which peripheral instances are in use and what they connect to -->
<!-- e.g.                                                           -->
<!--   USART2  TX=PA2  RX=PA3   Modbus RTU, RS-485                  -->
<!--   TIM2    one-pulse mode   Modbus inter-frame gap timer        -->
<!--   USB     CDC VCP          debug / host interface              -->
## RTOS Configuration
<!-- RTOS in use, or "bare-metal"                                    -->
<!-- If RTOS: kernel tick rate, heap size, configMAX_SYSCALL priority-->
<!-- Task inventory: name, priority, stack size                      -->
## Memory Budget
<!-- Flash total / used                                              -->
<!-- RAM total / used                                                -->
<!-- Notable allocations (large buffers, DMA regions, etc.)          -->
## Project-Specific Conventions
<!-- Anything that overrides or extends the skill for this project   -->
<!-- only. Keep this short; if a convention applies broadly, it      -->
<!-- belongs in the skill, not here.                                 -->
## Known Issues and Constraints
<!-- Errata workarounds, hardware quirks, temporary stubs, etc.      -->
<!-- Use the @todo format from the coding standard for in-code items -->
## External Dependencies
<!-- Libraries, repos, or submodules pulled in and their versions    -->
<!-- e.g. nanoMODBUS @ 1.0.0, FreeRTOS Kernel @ 11.1.0               -->