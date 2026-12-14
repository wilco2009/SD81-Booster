------------------------------------------------------------------------

![](media/image1.png){width="4.375in" height="3.125in"}

**User Manual**

*Expansion interface for Sinclair ZX81*

**SD · AY Sound · Speech · 512KB RAM · RTC**

Version 1.0

*Open hardware and open source software*

**Table of Contents**

[Quick Start Guide](#quick-start-guide)

[1. Introduction](#introduction)

[2. Hardware Description](#hardware-description)

[2.1 Right Side Panel](#right-side-panel)

[2.2 Left Side Panel and Rear Panel](#left-side-panel-and-rear-panel)

[2.3 Top Panel --- Status LEDs](#top-panel-status-leds)

[2.4 STAT LED Status Table](#stat-led-status-table)

[3. Box Contents](#box-contents)

[4. Installation](#installation)

[4.1 Before Connecting the Interface](#before-connecting-the-interface)

[4.2 Connection](#connection)

[4.3 Installation Check](#installation-check)

[5. microSD Card Preparation](#microsd-card-preparation)

[5.1 Card Format](#card-format)

[5.2 Permitted Characters in Filenames](#permitted-characters-in-filenames)

[5.3 Recommended Folder Structure](#recommended-folder-structure)

[5.4 The AUTOEXEC Program](#the-autoexec-program)

[6. Getting Started](#getting-started)

[6.1 Load Modes: SD or Tape](#load-modes-sd-or-tape)

[6.2 Loading Your First Program from SD](#loading-your-first-program-from-sd)

[7. Loading and Saving from SD](#loading-and-saving-from-sd)

[7.1 Load a Program](#load-a-program)

[7.2 Save a Program](#save-a-program)

[7.3 Load and Save Memory Blocks (Machine Code)](#load-and-save-memory-blocks-machine-code)

[7.4 Always Load from Tape (Regardless of Mode)](#always-load-from-tape-regardless-of-mode)

[7.5 Game Compatibility Notes](#game-compatibility-notes)

[7.6 Recognised File Formats](#recognised-file-formats)

[7.7 Loading EightyOne Snapshots --- Z81 Command](#loading-eightyone-snapshots-z81-command)

[8. File and Directory Management](#file-and-directory-management)

[8.1 View SD Contents](#view-sd-contents)

[8.2 Change Directory](#change-directory)

[8.3 Create and Delete Folders](#create-and-delete-folders)

[8.4 Delete, Rename and Copy Files](#delete-rename-and-copy-files)

[8.5 Free Space on SD](#free-space-on-sd)

[8.6 T81 Directories (feature in alpha stage)](#t81-directories-feature-in-alpha-stage)

[9. Additional Features](#additional-features)

[9.1 WAV Audio File Playback](#wav-audio-file-playback)

[9.2 Real Time Clock --- RTC Command](#real-time-clock-rtc-command)

[9.3 RTC Battery Status --- BAT Command](#rtc-battery-status-bat-command)

[9.4 Extended RAM Mode --- RAM48 Command](#extended-ram-mode-ram48-command)

[9.5 Text File Display --- THEN PRINT Command](#text-file-display-then-print-command)

[Built-in Help System](#built-in-help-system)

[9.6 Programmable Joystick --- JOY Command](#programmable-joystick-joy-command)

[9.7 WiFi Module (optional)](#wifi-module-optional)

[9.8 Telnet Terminal --- TELNET](#telnet-terminal-telnet)

[9.9 Network games](#network-games)

[9.10 Bluetooth mouse, keyboard and gamepad](#bluetooth-mouse-keyboard-and-gamepad)

[9.10.1 Pairing and commands](#pairing-and-commands)

[9.10.2 The mouse](#the-mouse)

[9.10.3 The keyboard](#the-keyboard)

[9.10.4 The gamepad](#the-gamepad)

[9.10.5 Web console and common problems](#web-console-and-common-problems)

[10. Sound](#sound)

[10.1 PLAY Command --- Music with the AY chip](#play-command-music-with-the-ay-chip)

[10.2 VGM Player --- Background Music](#vgm-player-background-music)

[10.3 PEG Effects Generator --- Programmable Sound Effects](#peg-effects-generator-programmable-sound-effects)

[10.4 Speech Synthesis --- SAY Command](#speech-synthesis-say-command)

[Background Playback](#background-playback)

[How the synthesiser works](#how-the-synthesiser-works)

[11. Memory Management](#memory-management)

[11.1 Basic Concepts: Blocks and Pages](#basic-concepts-blocks-and-pages)

[11.2 MAP Command --- Assign pages to blocks](#map-command-assign-pages-to-blocks)

[11.3 MC45 Mode --- Machine Code in Blocks 4 and 5](#mc45-mode-machine-code-in-blocks-4-and-5)

[Extending MC45 to blocks 6 and 7](#extending-mc45-to-blocks-6-and-7)

[11.4 Boot with Alternative ROM](#boot-with-alternative-rom)

[11.5 User-Definable Characters (128C / 64C / 256C)](#user-definable-characters-128c-64c-256c)

[Example: Spectrum-style start screen](#example-spectrum-style-start-screen)

[12. Advanced BASIC Extensions](#advanced-basic-extensions)

[12.1 String Manipulation](#string-manipulation)

[12.2 Memory Block Copy and Fill](#memory-block-copy-and-fill)

[12.3 Machine Code Execution](#machine-code-execution)

[12.4 Input/Output Port Access](#inputoutput-port-access)

[12.5 16-bit Memory Access](#bit-memory-access)

[12.6 Directory Access from a Program](#directory-access-from-a-program)

[13. Program Examples](#program-examples)

[13.1 Real Time Clock (RTC)](#real-time-clock-rtc)

[13.2 RTC Battery Status (BAT)](#rtc-battery-status-bat)

[13.3 MC45 Mode Check](#mc45-mode-check)

[13.4 Superfast Mode --- Speed Demonstration](#superfast-mode-speed-demonstration)

[13.5 Spectrum Image Loading](#spectrum-image-loading)

[13.6 Wide Screen Modes --- COL80 / COL70 / COL32 Commands](#wide-screen-modes-col80-col70-col32-commands)

[13.7 ESTELA: a 256-colour shoot-\'em-up](#estela-a-256-colour-shoot-em-up)

[Installation and loading](#installation-and-loading)

[The title](#the-title)

[Keys](#keys)

[How to play](#how-to-play)

[The music](#the-music)

[If it does not start](#if-it-does-not-start)

[For programmers](#for-programmers)

[13.8 SOLITARIO: Klondike with a mouse](#solitario-klondike-with-a-mouse)

[13.9 SCUMM: Maniac Mansion, Zak McKracken and Monkey Island](#scumm-maniac-mansion-zak-mckracken-indiana-jones-and-monkey-island)

[14. Error Codes](#error-codes)

[15. For Programmers](#for-programmers-1)

[15.1 Expansion ROM Map](#expansion-rom-map)

[15.2 I/O Ports and MCU Protocol](#io-ports-and-mcu-protocol)

[VSYNC Synchronisation](#vsync-synchronisation)

[15.3 Memory Mapper (port E7h)](#memory-mapper-port-e7h)

[15.4 Debug Console (USB-C Port)](#debug-console-usb-c-port)

[15.5 Complete MCU Command Table](#complete-mcu-command-table)

[Error codes returned by commands](#error-codes-returned-by-commands)

[System commands](#system-commands)

[Filesystem commands](#filesystem-commands)

[Hardware control commands](#hardware-control-commands)

[Speech synthesis commands](#speech-synthesis-commands)

[AY / sound commands](#ay-sound-commands)

[VGM commands](#vgm-commands)

[PEG commands](#peg-commands)

[RTC and battery commands](#rtc-and-battery-commands)

[Network commands (NET)](#network-commands-net)

[16. Troubleshooting](#troubleshooting)

[16.1 Interface Does Not Boot or ZX81 Freezes](#interface-does-not-boot-or-zx81-freezes)

[16.2 microSD Card Problems](#microsd-card-problems)

[16.3 Clock Loses Time on Power Off](#clock-loses-time-on-power-off)

[16.4 Joystick Does Not Respond](#joystick-does-not-respond)

[16.5 Sound Does Not Work](#sound-does-not-work)

[16.6 Firmware Update Errors](#firmware-update-errors)

[16.7 Using the Debug Console as a Diagnostic Tool](#using-the-debug-console-as-a-diagnostic-tool)

[16.8 Hardware Test Program --- SD81TEST](#hardware-test-program-sd81test)

[17. Firmware Update](#firmware-update)

[17.1 Microcontroller (MCU) Update](#microcontroller-mcu-update)

[17.2 FPGA Update](#fpga-update)

[18. Glossary](#glossary)

[19. Firmware Version History](#firmware-version-history)

[20. References](#references)

[The SD81 Booster Project](#the-sd81-booster-project)

[Tools](#tools)

[Technical Reference Documentation](#technical-reference-documentation)

[ZX81 ROM](#zx81-rom)

[Project Credits](#project-credits)

[Appendix A --- Complete PLAY Command Reference](#appendix-a-complete-play-command-reference)

[Duration Table](#duration-table)

[Envelope Table (W)](#envelope-table-w)

[Complete Command Table](#complete-command-table)

[Appendix B --- PEG Effects Generator Reference](#appendix-b-peg-effects-generator-reference)

[Appendix C --- Speech Synthesiser Dictionary](#appendix-c-speech-synthesiser-dictionary)

[Recognised Words (selection by length)](#recognised-words-selection-by-length)

[Punctuation and Pauses](#punctuation-and-pauses)

[Direct Allophones (advanced use)](#direct-allophones-advanced-use)

[Appendix D --- Memory Paging System](#appendix-d-memory-paging-system)

[Initial Page Assignment](#initial-page-assignment)

[Use Rules](#use-rules)

[ROM Modification](#rom-modification)

[Appendix E --- Chroma81 Interface Port (7FEFh)](#appendix-e-chroma81-interface-port-7fefh)

[Writing (OUT 7FEFh)](#writing-out-7fefh)

[Border colour format (bits 2-0, GRB format)](#border-colour-format-bits-2-0-grb-format)

[Reading (IN 7FEFh)](#reading-in-7fefh)

[Appendix F --- Superfast and Spectrum Modes](#appendix-f-superfast-and-spectrum-modes)

[The Video Problem in the Original ZX81](#the-video-problem-in-the-original-zx81)

[Superfast Mode](#superfast-mode)

[Fine Horizontal Scroll (Superfast)](#fine-horizontal-scroll-superfast)

[Hardware Scrolling (Native HiRes and Spectrum)](#hardware-scrolling-native-hires-and-spectrum)

[Alternative Screen Address (Superfast)](#alternative-screen-address-superfast)

[Alternative Attribute Table (Chroma Mode 1, Superfast)](#alternative-attribute-table-chroma-mode-1-superfast)

[Spectrum Mode](#spectrum-mode)

[Border control](#border-control)

[VSYNC Synchronisation](#vsync-synchronisation-1)

[Double buffering (present-blit)](#double-buffering-present-blit)

[How the interface generates the image (without double buffering)](#how-the-interface-generates-the-image-without-double-buffering)

[What double buffering changes](#what-double-buffering-changes)

[WRX with the 8-16K RAM](#wrx-with-the-8-16k-ram)

[160x100 256-Colour Mode](#x100-256-colour-mode)

[16-Colour Palette](#colour-palette)

[160x200 16-Colour Mode, with Window, Sprites and Text](#x200-16-colour-mode-with-window-sprites-and-text)

[Ring Scroll of the 160-Pixel Modes](#ring-scroll-of-the-160-pixel-modes)

[Image Viewers: PHOTO, IMGVIEW, BMP and JPG Files](#image-viewers-photo-imgview-bmp-and-jpg-files)

[Control POKEs summary](#control-pokes-summary)

[Appendix G --- Audio Technical Reference: AY chip, VGM and allophones](#appendix-g-audio-technical-reference-ay-chip-vgm-and-allophones)

[AY-3-8910/12 Chip Registers](#ay-3-891012-chip-registers)

[I/O Ports --- Two ZonX-81 Compatible AY Chips](#io-ports-two-zonx-81-compatible-ay-chips)

[VGM Player Opcodes](#vgm-player-opcodes)

[SP0256-AL2 Allophone Table](#sp0256-al2-allophone-table)

[Appendix H --- Hardware sprites](#appendix-h-hardware-sprites)

[Coordinate system](#coordinate-system)

[Sprites in 70 and 80 columns](#sprites-in-70-and-80-columns)

[Address map (POKE 2100-2131)](#address-map-poke-2100-2131)

[How each pixel is drawn](#how-each-pixel-is-drawn)

[Colour format](#colour-format)

[Format B: 4 bits per pixel with a graphic sheet](#format-b-4-bits-per-pixel-with-a-graphic-sheet)

[Extra sprites](#extra-sprites)

[Priority between overlapping sprites](#priority-between-overlapping-sprites)

[BASIC commands](#basic-commands)

[Capacity](#capacity)

[Appendix I --- CP/M: an alternative operating system](#appendix-i-cpm-an-alternative-operating-system)

[CP/M 2.2: the two build modes](#cpm-2.2-the-two-build-modes)

[Installation and boot](#installation-and-boot)

[Banked memory](#banked-memory)

[Disks: A: to D: (SD card) and E: (RAM)](#disks-a-to-d-sd-card-and-e-ram)

[Keyboard](#keyboard)

[Real-time clock](#real-time-clock)

[Console: 256-character colour terminal](#console-256-character-colour-terminal)

[Calling the BIOS directly](#calling-the-bios-directly)

[Communications](#communications)

[Included utilities](#included-utilities)

[CP/M keyboard table](#cpm-keyboard-table)

[CP/M 3 memory map (summary)](#cpm-3-memory-map-summary)

[CP/M and the debugger](#cpm-and-the-debugger)

[Appendix J --- The file explorer](#appendix-j-the-file-explorer)

[Boot](#boot)

[Navigation](#navigation)

[What happens when you select a file](#what-happens-when-you-select-a-file)

[File operations](#file-operations)

[Text editing (new folder / rename / filter)](#text-editing-new-folder-rename-filter)

[Configuration panel (S)](#configuration-panel-s)

[Text viewer (.TXT)](#text-viewer-.txt)

[Hex viewer](#hex-viewer)

[How a file is returned to BASIC](#how-a-file-is-returned-to-basic)

[Assembling](#assembling)

[Appendix K --- The EightyOne-CrossPlatform emulator](#appendix-k-the-eightyone-crossplatform-emulator)

[What is emulated](#what-is-emulated)

[Enabling the SD81 Booster](#enabling-the-sd81-booster)

[The virtual SD card](#the-virtual-sd-card)

[Choosing the folder](#choosing-the-folder)

[The ROM](#the-rom)

[Editing the card while the emulator runs](#editing-the-card-while-the-emulator-runs)

[Starting up: reset, boot keys and AUTOEXEC](#starting-up-reset-boot-keys-and-autoexec)

[Boot keys](#boot-keys)

[AUTOEXEC](#autoexec)

[Display, sound and joystick](#display-sound-and-joystick)

[Display](#display)

[Sound](#sound-1)

[Joystick](#joystick)

[Snapshots](#snapshots)

[From the emulator\'s menu](#from-the-emulators-menu)

[From the ZX81](#from-the-zx81)

[Loading while the SD81 is not enabled](#loading-while-the-sd81-is-not-enabled)

[CP/M Disk Manager](#cpm-disk-manager)

[Debug Window: SD81 Booster panel](#debug-window-sd81-booster-panel)

[The Serial Console](#the-serial-console)

[The window](#the-window)

[The QS button and the LED](#the-qs-button-and-the-led)

[Console commands](#console-commands)

[Messages](#messages)

[The hardware debugger](#the-hardware-debugger)

[Setting it up](#setting-it-up)

[Using it](#using-it)

[Typical session](#typical-session)

[Snapshots from the debugger](#snapshots-from-the-debugger)

[Command line and INI options](#command-line-and-ini-options)

[Command line](#command-line)

[INI options for automatic starts](#ini-options-for-automatic-starts)

[Script mode: automated tests](#script-mode-automated-tests)

[The script](#the-script)

[Interactive mode](#interactive-mode)

[Example](#example)

[Not implemented (design limits)](#not-implemented-design-limits)

[Differences from the real hardware](#differences-from-the-real-hardware)

[Troubleshooting](#troubleshooting-1)

[Appendix L --- Hardware debugger](#appendix-l-hardware-debugger)

[What you need](#what-you-need)

[The QuickSilva button](#the-quicksilva-button)

[The debugger screen](#the-debugger-screen)

[Snapshots](#snapshots-1)

[The USB console](#the-usb-console)

[From a web browser](#from-a-web-browser)

[Symbols](#symbols)

[Trace and history](#trace-and-history)

[For programmers: the OUT trap](#for-programmers-the-out-trap)

[Limitations](#limitations)

[Appendix M --- Networking for programmers: MQTT and turn-based games](#appendix-m-networking-for-programmers-mqtt-and-turn-based-games)

[MQTT commands](#mqtt-commands)

[Cryptographic hashing and random numbers](#cryptographic-hashing-and-random-numbers)

[The servers: /SYS/NET.CFG](#the-servers-sysnet.cfg)

[States and errors](#states-and-errors)

[Rooms and messages in the games](#rooms-and-messages-in-the-games)

[The net.inc library and the game.inc controller](#the-net.inc-library-and-the-game.inc-controller)

[Trying it by hand](#trying-it-by-hand)

[Appendix N --- Bluetooth for programmers: mouse, keyboard and gamepad](#appendix-n-bluetooth-for-programmers-mouse-keyboard-and-gamepad)

[The mouse: the debugger port, index 20](#the-mouse-the-debugger-port-index-20)

[The mouse: MCU command 77](#the-mouse-mcu-command-77)

[The keyboard and the gamepad: MCU command 78](#the-keyboard-and-the-gamepad-mcu-command-78)

[Appendix O --- Z80 segments CS, DS, ES and SS](#appendix-o-z80-segments-cs-ds-es-and-ss)

[Programming model](#programming-model)

[What goes through each segment](#what-goes-through-each-segment)

[Rules and limitations](#rules-and-limitations)

*When opening the document, right-click on the table of contents and select \'Update Field\' to see page numbers.*

# Quick Start Guide

If you have just opened the box and want to get started as quickly as possible, follow these five steps:

**1. Prepare the microSD card**

- Format a microSD card in FAT32.

- Copy the SYS folder and all its contents to the root of the card. Without this folder the interface will not boot.

- Copy your .P files to the card, organised in folders if you wish.

**2. Connect the interface**

- Turn off the ZX81.

- Connect the SD81 Booster to the rear expansion port of the ZX81.

- Insert the microSD card into the interface slot.

**3. Power on and check**

- Turn on the ZX81. It should boot normally showing the K cursor.

- The STAT LED on the top panel should light up solid green.

**4. Load your first program**

> LOAD FAST \"NAME\"

Replace NAME with the filename without the .P extension.

**5. Want to explore what\'s on the SD?**

> LOAD \*DIR

| **ℹ** | *For more details on any of these steps, refer to the corresponding sections of the manual.* |
|------|------------------------------------------------------------------|

# 1. Introduction

The SD81 Booster is an open hardware expansion interface for the Sinclair ZX81 that considerably extends the computer\'s original capabilities. Its main features include:

- Loading and saving from microSD card in .P format, the same used by the most popular emulators.

- Up to 512 KB of RAM via a memory mapper in 8 KB blocks.

- AY-3-8910/12 sound chip emulation with support for the PLAY command.

- VGM file player running in the background.

- Speech synthesis with audio samples stored in the microcontroller\'s internal memory.

- Up to 128 user-definable characters, with compatibility with the QuickSilva interface character definition mode.

- Chroma81 interface compatibility, providing RGB colour video output for the ZX81.

- Full compatibility with the original tape routines and the ZX Printer.

# 2. Hardware Description

The SD81 Booster is a compact enclosure that connects to the ZX81\'s rear expansion port. On its exterior you will find all the connectors and controls needed to make use of its features.

| **ℹ** | *The images in this section are provisional 3D design renders and will be replaced with photographs of the final product before launch.* |
|------|------------------------------------------------------------------|

## 2.1 Right Side Panel

![](media/image2.png){width="5.0in" height="3.125in"}

*Right side view: RESET, QSILVA, MICRO-SD and USB*

The right side panel presents, from left to right:

- RESET button: resets the entire system (ZX81 + interface).

- QSILVA button: toggles between the QuickSilva interface character set and the standard ZX81 ROM character set. Each press switches between one and the other. Held for 1 to 3 seconds, it pauses the program and shows the debugger; for more than 3 seconds, it saves a snapshot (see Appendix L).

- MICRO-SD slot: insert the microSD card here with your programs, ROMs and system data.

- USB-C port: has two uses. As a firmware update port in case USB recovery is needed (see section 17). As a debug console: when connected to a computer a serial port associated with the CH340 chip appears (may require drivers). With a serial terminal program it is possible to monitor the interface\'s status and error messages in real time.

## 2.2 Left Side Panel and Rear Panel

![](media/image3.png){width="5.0in" height="2.5520833333333335in"}

*Left side view: JOYSTICK DB9 connector*

- JOYSTICK connector (DB9): joystick port compatible with standard 9-pin joysticks (Atari/Commodore type). The mapping of joystick buttons to ZX81 keys is fully programmable via the LOAD \*JOY command (see section 9.6).

![](media/image4.png){width="5.0in" height="3.1354166666666665in"}

*Rear view: RGB SCART connector*

- RGB connector (SCART): RGB colour video output compatible with the Chroma81 interface. Allows the ZX81 to be connected to monitors and televisions with SCART input for high quality colour image.

## 2.3 Top Panel --- Status LEDs

![](media/image5.png){width="3.75in" height="3.59375in"}

*Top view: STAT and SD LEDs*

The top panel incorporates two indicator lights:

- STAT LED (status): indicates the general state of the interface through different colours and blink patterns (see table in section 2.4).

- SD LED (card access): blinks during read or write operations on the microSD card.

## 2.4 STAT LED Status Table

The STAT LED indicates the state of the interface through colour and blink combinations, organised in three phases:

<table style="width:100%;">
<colgroup>
<col style="width: 34%" />
<col style="width: 65%" />
</colgroup>
<thead>
<tr>
<th style="text-align: center;"><strong>Colour / Pattern</strong></th>
<th style="text-align: center;"><strong>Meaning</strong></th>
</tr>
</thead>
<tbody>
<tr>
<td colspan="2" style="text-align: center;"><strong>Firmware update</strong></td>
</tr>
<tr>
<td style="text-align: center;"><strong>Blue/Red blink</strong></td>
<td style="text-align: center;">Error initialising SD card</td>
</tr>
<tr>
<td style="text-align: center;"><strong>Solid yellow</strong></td>
<td style="text-align: center;">Updating firmware</td>
</tr>
<tr>
<td style="text-align: center;"><strong>White/Red blink</strong></td>
<td style="text-align: center;">Update error</td>
</tr>
<tr>
<td colspan="2" style="text-align: center;"><strong>Boot</strong></td>
</tr>
<tr>
<td style="text-align: center;"><strong>Red blinking</strong></td>
<td style="text-align: center;">Initialising serial port</td>
</tr>
<tr>
<td style="text-align: center;"><strong>Orange blinking</strong></td>
<td style="text-align: center;">Start-up: resetting the Z80 and the FPGA</td>
</tr>
<tr>
<td style="text-align: center;"><strong>Solid blue</strong></td>
<td style="text-align: center;">Quick Silva button held down: start-up waits until it is released (more than 5 s: the clock is reset)</td>
</tr>
<tr>
<td style="text-align: center;"><strong>Pink blinking</strong></td>
<td style="text-align: center;">Initialising the SD card and waiting for the FPGA</td>
</tr>
<tr>
<td style="text-align: center;"><strong>Blue/Red blink</strong></td>
<td style="text-align: center;">Error initialising the SD card or opening /SYS/SDBOOST.ROM</td>
</tr>
<tr>
<td style="text-align: center;"><strong>Orange/Red blink</strong></td>
<td style="text-align: center;">Error writing ROM to RAM</td>
</tr>
<tr>
<td style="text-align: center;"><strong>Yellow blink</strong></td>
<td style="text-align: center;">Initialising RTC</td>
</tr>
<tr>
<td style="text-align: center;"><strong>Solid green</strong></td>
<td style="text-align: center;">System initialised successfully</td>
</tr>
<tr>
<td colspan="2" style="text-align: center;"><strong>Operation</strong></td>
</tr>
<tr>
<td style="text-align: center;"><strong>Solid green</strong></td>
<td style="text-align: center;">Interface ready, Quick Silva mode off</td>
</tr>
<tr>
<td style="text-align: center;"><strong>Solid cyan</strong></td>
<td style="text-align: center;">Interface ready, Quick Silva mode on</td>
</tr>
</tbody>
</table>

# 3. Box Contents

When you open the SD81 Booster box you will find:

- 1× SD81 Booster interface

- 1× microSD card (pre-formatted)

- 1× CR2032 button battery (pre-installed in the interface)

- This user manual

| **⚠** | *If any of these items are missing or damaged, contact the seller before connecting the interface.* |
|------|------------------------------------------------------------------|

# 4. Installation

### 4.1 Before Connecting the Interface

- Make sure the ZX81 is powered off before connecting or disconnecting the interface.

- The SD81 Booster connects to the ZX81\'s rear expansion port.

- The interface is not compatible with devices that replace the ZX81\'s internal ROM.

### 4.2 Connection

1.  Turn off the ZX81.

2.  Align the SD81 Booster connector with the ZX81\'s rear expansion port. Make sure the pins are correctly aligned.

3.  Push gently until the connector is fully inserted. Do not force the connection.

4.  Insert the microSD card into the interface slot (see section 5).

5.  Turn on the ZX81.

| **⚠** | *Connecting or disconnecting the interface while the ZX81 is powered on may damage both the interface and the computer.* |
|------|------------------------------------------------------------------|

### 4.3 Installation Check

When powering on the ZX81 with the SD81 Booster correctly installed, the computer should boot normally showing the usual K cursor. The interface does not modify the system boot process.

To verify the interface is working, type the following command in BASIC and press ENTER:

> LOAD \*VER

| **ℹ** | *The asterisk \* is obtained by pressing SHIFT + B. The interface will display the installed firmware version.* |
|------|------------------------------------------------------------------|

If the computer freezes or does not boot correctly, disconnect the interface and make sure the connector is properly aligned.

# 5. microSD Card Preparation

### 5.1 Card Format

The SD81 Booster requires a microSD card formatted in FAT32. The card included in the box is already correctly formatted and prepared.

If you use your own card, follow these steps:

6.  Format the card in FAT32: on Windows, right-click on the card → Format → FAT32. On macOS or Linux, use a disk formatting tool and select FAT32.

7.  Copy the SYS folder and all its contents (included in the interface software package) to the root of the SD card. This folder contains essential files for the interface to operate.

| **⚠** | *The interface does not support exFAT or NTFS format. The SYS folder is essential: it contains the ROM files needed for the interface to boot. Without it, the interface will not work.* |
|------|------------------------------------------------------------------|

### 5.2 Permitted Characters in Filenames

Due to the ZX81 keyboard limitations, only the following characters may be used in file and folder names:

- Letters: A to Z (always uppercase when saving)

- Numbers: 0 to 9

- Symbols: . , ; \$ ( ) = + -

- The / character is used as a directory separator and cannot be used in filenames.

| **💡** | *Avoid ending a filename with a space or a period, as some operating systems may have trouble reading that file from a computer.* |
|------|------------------------------------------------------------------|

### 5.3 Recommended Folder Structure

The interface will search the SD card root by default. You can organise your programs in subfolders. The following structure is recommended:

> /
>
> ├── AUTOEXEC.P ← Program that runs when you type RUN
>
> ├── JUEGOS/
>
> │ ├── MANIC.P
>
> │ └── PACMAN.P
>
> ├── DEMOS/
>
> └── SYS/ ← System folder (mandatory, do not modify)

### 5.4 The AUTOEXEC Program

If a file called AUTOEXEC.P exists in the SD root, it will be automatically loaded and executed when the RUN command is typed on a ZX81 with no program loaded. This is useful for creating custom startup menus.

# 6. Getting Started

### 6.1 Load Modes: SD or Tape

By default, the BASIC LOAD and SAVE commands work with tape, exactly as on a ZX81 without an interface. This ensures full compatibility with original tape software.

To use the SD card, you have two options:

**Option A --- Activate SD mode permanently:** Type in BASIC:

> LOAD FAST

| **ℹ** | *The word FAST is obtained with SHIFT + F, not by typing the letters one by one. From that point on all LOAD and SAVE commands will use the SD by default. If you need to load from tape while in SD mode, use LOAD SLOW \"name\" to force audio loading for that specific operation.* |
|------|------------------------------------------------------------------|

To return to tape mode by default:

> LOAD SLOW

| **ℹ** | *SLOW is obtained with SHIFT + D. From that point on all LOAD and SAVE commands will use tape by default, and FAST must be explicitly added to load from SD.* |
|------|------------------------------------------------------------------|

**Option B --- Load from SD without changing mode:** Add FAST directly to the load command (see section 7).

### 6.2 Loading Your First Program from SD

Once SD mode is active (or using LOAD FAST), loading a program is straightforward. Replace NAME with the name of your file (without the .P extension):

> LOAD FAST \"NAME\"

Press ENTER. The program will load in a few moments and will start automatically if it has auto-run.

| **💡** | *If you do not remember the exact filename, you can view the SD contents with the command LOAD \*DIR (see section 8).* |
|------|------------------------------------------------------------------|

# 7. Loading and Saving from SD

### 7.1 Load a Program

To load a program from the SD card:

> LOAD FAST \"NAME\"

The interface will first try the exact filename. If not found, it will automatically try adding the .P extension.

To load from a subfolder:

> LOAD FAST \"JUEGOS/PACMAN\"

To load and run from a specific line number:

> LOAD FAST \"NAME\" THEN GOTO 100

To load without auto-running:

> LOAD FAST \"NAME\" THEN STOP

| **ℹ** | *THEN, GOTO y STOP are ZX81 BASIC tokens, not written letter by letter.* |
|------|------------------------------------------------------------------|

### 7.2 Save a Program

To save a program to the SD card:

> SAVE FAST \"NAME\"

The interface always appends the .P extension to the saved file.

| **⚠** | *If a file with that name already exists, it will be overwritten without warning.* |
|------|------------------------------------------------------------------|

### 7.3 Load and Save Memory Blocks (Machine Code)

To load a block of data to a specific memory address:

> LOAD FAST \"NAME\" CODE 30000

| **ℹ** | *Unlike the ZX Spectrum, the address after CODE is mandatory. Files on SD do not store the load address in a header.* |
|------|------------------------------------------------------------------|

| **⚠** | *The FAST token is mandatory for CODE to work correctly. If LOAD \"NAME\" CODE 30000 is used without FAST (even with SD mode active), the file will be loaded at the default address 16393 (4009h), ignoring the specified address. This is a firmware compatibility limitation.* |
|------|------------------------------------------------------------------|

To save a memory block to SD:

> SAVE FAST \"NAME\" CODE 30000,2048

Where 30000 is the start address and 2048 is the length in bytes.

### 7.4 Always Load from Tape (Regardless of Mode)

If SD mode is active but you want to load a specific file from tape:

> LOAD SLOW \"NAME\"

### 7.5 Game Compatibility Notes

Some games require special initialisation before loading. The most common cases are:

- **LOAD \*128C** before loading: the game uses user-definable characters mode.

- **LOAD FAST** before loading: some games have multiple files. Running LOAD FAST without a name activates SD mode for all subsequent LOAD and SAVE commands, allowing the game to load its additional files automatically.

- **LOAD \*ROMLOCK** before loading: some old programs write to addresses in the ROM area on their own (for example to probe for RAM), unaware that the interface uses some of them as configuration ports (2041-2075, 2090-2099 and the sprites, 2100-2131). With LOAD \*ROMLOCK those writes are ignored, as with a real ROM; LOAD \*ROMLOCK STOP restores normal behaviour. It is off by default and can only be changed with the command, never by a memory write.

### 7.6 Recognised File Formats

The LOAD FAST command automatically detects the file type by extension and behaves differently accordingly:

| **Extension** | **Behaviour** |
|-----------|-------------------------------------------------------------|
| **.P** | Standard ZX81 BASIC program. The interface calculates the real program size from the system variables and discards trailing bytes at the end of the file. |
| **.81** | Same as .P. |
| **.P81** | Multi-program format. The interface skips the embedded filename before reading the data. |
| **.B81** | BASIC program in text form: the interface converts it to .P when loading it. If it has errors, see them with LOAD THEN PRINT \"\*B81ERR\". |
| **.ROM** | ROM file. The interface loads the content at address 0 of the address space and resets the system. Control does not return to BASIC. |
| **.WAV** | Uncompressed audio file (PCM). The interface plays it directly instead of loading it into memory. |
| **Others** | The file is loaded entirely into memory as-is, without any processing. |

.T81 files, which hold several programs, are used as if they were folders (see 8.6).

| **⚠** | *Loading a file with the .ROM extension via LOAD FAST causes an immediate system reset. Make sure the file contains a valid ROM before loading it, as a corrupted file could leave the system in an unrecoverable state until it is rebooted with another ROM.* |
|------|------------------------------------------------------------------|

### 7.7 Loading EightyOne Snapshots --- Z81 Command

The LOAD \*Z81 command restores a .Z81 snapshot saved with the EightyOne emulator (see Appendix K): the memory and the full processor state, so the program carries on exactly where it was saved.

**Load a snapshot:**

> LOAD \*Z81 \"GAME.Z81\"

The name must include the .Z81 extension and may include a path, just like LOAD FAST. Besides memory and registers, the NMI state, WRX mode, character generator (64, 128 or 256) and Chroma81 colour (colour RAM and mode) are restored if the snapshot includes them; anything missing from the file is left as it was. If the file doesn\'t exist or isn\'t a valid snapshot, the command ends with an error. Snapshots are loaded by the hardware debugger (Appendix L): the monitor /SYS/DEBUG.BIN must be on the SD card (it comes in SD Content), and the command cannot be used while the program is stopped in the debugger or while another snapshot is being saved or loaded. In those cases it ends with error P and nothing is loaded.

It is also useful for programs that don\'t start properly with the interface connected: save a snapshot in the emulator with the program already running and load it directly, skipping its startup code. The file explorer (Appendix J) loads .Z81 files with this command.

Don\'t use LOAD FAST on a .Z81 file: since it isn\'t a recognised extension (see 7.6), it would be loaded into memory as-is, without being interpreted.

| **⚠** | *EightyOne snapshots are restored as the Z80 sees them (8K to 64K). Those saved by the SD81 Booster itself (see Appendix L) also hold the extended RAM pages and their assignment, the control POKEs, the sound and the interface state, and LOAD \*Z81 restores them in full when the debugger is loaded (/SYS/DEBUG.BIN). Without the debugger no snapshot can be loaded (error P).* |
|------|------------------------------------------------------------------|

# 8. File and Directory Management

### 8.1 View SD Contents

To list the files in the current directory:

> LOAD \*DIR

To list the files in a specific folder:

> LOAD \*DIR \"JUEGOS\"

Wildcards in Unix style can be used:

- \* matches any number of characters (including none).

- ? matches exactly one character.

| **ℹ** | *\* matches all files regardless of whether they have an extension or not. In contrast, \*.\* only matches files that contain a dot in their name. To list all files, use \*, not \*.\*.* |
|------|------------------------------------------------------------------|

For example, to list only .P files:

> LOAD \*DIR \"\*.P\"

| **ℹ** | *If the listing does not fit on screen, \... will appear on the bottom line. Press any key to continue, or SPACE to cancel.* |
|------|------------------------------------------------------------------|

### 8.2 Change Directory

To change to a subdirectory:

> LOAD \*CD \"JUEGOS\"

To go back to the root:

> LOAD \*CD \"/\"

View the current directory:

> LOAD \*PWD

The paths used by LOAD, SAVE and LOAD THEN PRINT accept «..» (the directory above): for example, LOAD FAST \"../GAME.BIN\" loads GAME.BIN from the parent of the current directory.

### 8.3 Create and Delete Folders

To create a subdirectory in the current directory:

> LOAD \*MD \"NEWFOLDER\"

To remove an empty folder:

> LOAD \*RD \"EMPTYFOLDER\"

### 8.4 Delete, Rename and Copy Files

To delete a file:

> LOAD \*DEL \"FILE.P\"

To rename or move a file:

> LOAD \*MV \"OLD.P\" TO \"NEW.P\"

To copy a file:

> LOAD \*CP \"SOURCE.P\" TO \"DEST.P\"

| **ℹ** | *TO is a BASIC token (SHIFT + 4), not typed letter by letter.* |
|:----:|------------------------------------------------------------------|
| **ℹ** | *The date and time of the destination file is not preserved; the copied file will have the date and time of the moment of copying.* |
| **ℹ** | *If the destination already exists, \*CP overwrites it without asking. \*MV, on the other hand, refuses (error J).* |

### 8.5 Free Space on SD

> LOAD \*FREE

| **ℹ** | *This calculation may take several seconds to complete.* |
|-------|----------------------------------------------------------|

### 8.6 T81 Directories (feature in alpha stage)

| **⚠** | *This feature is currently in alpha stage. It may contain bugs and its behaviour or interface could change in future versions. Not recommended for production use.* |
|------|------------------------------------------------------------------|

The SD81 Booster supports a special file format with the .T81 extension that acts as a container for multiple ZX81 programs, similar to how a ZIP file contains several files. This allows distributing program collections in a single file.

To access the contents of a T81 file, use the LOAD \*CD command as if it were a normal directory:

> LOAD \*CD \"COLECCION.T81\"

From that point on, LOAD, LOAD \*DIR and LOAD \*OPENDIR commands operate on the T81 file contents instead of the FAT filesystem, allowing navigation and loading of programs in the same way as normal files.

To exit the T81 directory and return to the normal filesystem:

> LOAD \*CD \"/\"

| **ℹ** | *Alpha stage limitations: Write operations (LOAD \*DEL, LOAD \*MD, LOAD \*RD, LOAD \*MV, LOAD \*CP, SAVE) are not supported inside a T81 directory and will return an error.* |
|------|------------------------------------------------------------------|

# 9. Additional Features

## 9.1 WAV Audio File Playback

The interface can play uncompressed WAV audio files directly from the SD card simply by loading them with the usual command:

> LOAD FAST \"SOUND.WAV\"

If the file has the .WAV extension, the interface detects it automatically and plays it instead of trying to load it as a program. No special command is needed.

| **ℹ** | *Only uncompressed WAV audio files (PCM) are supported. Other audio formats are not compatible.* |
|------|------------------------------------------------------------------|

## 9.2 Real Time Clock --- RTC Command

The SD81 Booster incorporates a real time clock (RTC) with backup battery. The LOAD \*RTC command allows checking and setting the time and date from BASIC.

**Read the current date and time:**

> LOAD \*RTC

**Store the value in a string variable:**

> LOAD \*RTC TO R\$

**Set the date and time:**

> LOAD \*RTC=\"date/time\"

Six input formats are supported:

| **Format** | **Example** | **Description** |
|-----------------------|-----------------------|--------------------------|
| YYYY-MM-DD HH:MM:SS.CC | 2025-04-30 18:30:00.00 | Full date and time with hundredths |
| YYYY-MM-DD HH:MM:SS | 2025-04-30 18:30:00 | Full date and time |
| YYYY-MM-DD | 2025-04-30 | Date only |
| HH:MM:SS.CC | 18:30:00.00 | Time only with hundredths |
| HH:MM:SS | 18:30:00 | Time with seconds |
| HH:MM | 18:30 | Time (hours and minutes) |

**Examples:**

> LOAD \*RTC=\"2025-04-30 18:30:00\"
>
> LOAD \*RTC=\"2025-04-30\"
>
> LOAD \*RTC=\"18:30:00\"

**Example in a BASIC program:**

> 10 LOAD \*RTC TO R\$
>
> 20 PRINT \"Date and time: \";R\$

## 9.3 RTC Battery Status --- BAT Command

The SD81 Booster incorporates a CR2032 button battery that keeps the clock running when the ZX81 is powered off. This battery comes pre-installed from the factory and has an estimated life of several years under normal use conditions. When it runs out, it can be replaced by any standard CR2032 battery available from electronics shops.

The battery charge level can be checked from BASIC with the LOAD \*BAT command.

**Display battery status on screen:**

> LOAD \*BAT

**Store the status in a string variable:**

> LOAD \*BAT TO B\$

| **💡** | *If the clock frequently loses time when the computer is powered off, check the battery status with this command to see if it needs replacing.* |
|------|------------------------------------------------------------------|

## 9.4 Extended RAM Mode --- RAM48 Command

The LOAD \*RAM48 command activates extended RAM mode of 48 KB, which extends the memory available for BASIC programs and data beyond the usual limits.

**Activate extended RAM mode:**

> LOAD \*RAM48

**Deactivate to restore standard compatibility:**

> LOAD \*RAM48 STOP

| **ℹ** | *STOP is the BASIC token, not typed letter by letter. If any program has compatibility issues with RAM48 mode active, deactivate it with LOAD \*RAM48 STOP before loading it.* |
|------|------------------------------------------------------------------|

## 9.5 Text File Display --- THEN PRINT Command

The LOAD THEN PRINT command is the equivalent of the MS-DOS TYPE command or Linux cat: it displays the content of a text file directly on the ZX81 screen.

**Display a text file on screen:**

> LOAD THEN PRINT \"FILE\"

**Send the content to the ZX Printer:**

> LOAD THEN LPRINT \"FILE\"

**Redirect other command output to the ZX Printer:**

The LOAD LPRINT prefix can also be used with commands that normally display text on screen, to redirect their output directly to the ZX Printer:

> LOAD LPRINT DIR
>
> LOAD LPRINT DIR \"\*.P\"
>
> LOAD LPRINT FREE
>
> LOAD LPRINT PWD
>
> LOAD LPRINT VER

### Built-in Help System

If an asterisk \* is prepended to the filename, the interface automatically searches for a file with that name in the /MAN/ folder on the SD and appends the .TXT extension. This allows implementing a help system similar to the Linux man command:

> LOAD THEN PRINT \"\*PLAY\"

This command would look for the file /MAN/PLAY.TXT on the SD and display its content on screen. You can create your own help files in that folder to document your programs or commands.

**Example --- display game instructions:**

> 10 LOAD THEN PRINT \"\*INSTRUCTIONS\"

This would display the content of /MAN/INSTRUCTIONS.TXT, ideal for showing the instructions of a game or program from within the BASIC program itself.

The SD also carries the help for the Bluetooth commands: LOAD THEN PRINT \"\*KEYB\" (with the keyboard key combinations), \"\*PAD\" and \"\*MOUSE\" (files KEYB.TXT, PAD.TXT and MOUSE.TXT in the /MAN/ folder), and all three are listed in \"\*HELP\". See 9.10.

## 9.6 Programmable Joystick --- JOY Command

The SD81 Booster incorporates a DB9 joystick port whose button mapping is fully configurable. The LOAD \*JOY command allows assigning a ZX81 key to each direction and the fire button of the joystick.

**Syntax:**

> LOAD \*JOY \"up/down/left/right/fire\"

The configuration string contains exactly five characters, one for each joystick function in this order: up / down / left / right / fire.

**Example:**

> LOAD \*JOY \"QAOP \"

- Up → key Q

- Down → key A

- Left → key O

- Right → key P

- Fire → space key

**Special keys:**

The SHIFT and ENTER keys have no character of their own that can be typed inside the configuration string, so they are represented by two substitute characters: \* for SHIFT and \< for ENTER.

> LOAD \*JOY \"QAOP\<\"

In this example the fire button is assigned to the ENTER key.

| **💡** | *Check the controls of each game before configuring the joystick. Many ZX81 games use different key combinations, and with this command you can map them to any standard 9-pin joystick without modifying the software.* |
|------|------------------------------------------------------------------|

**Reading the configured keys.** LOAD \*JOY with no string shows on screen the five keys of the joystick, in the order in which they are set (up, down, left, right, fire; the space is shown as a space). LOAD \*JOY TO J\$ stores them in the string variable J\$ in that same order, so LOAD \*JOY J\$ puts them back as they were. At power-up they are QAOP and space. With an older STM32, it gives error B.

**They are kept when you power off.** The joystick keys, and those of the Bluetooth gamepad (9.10), are stored in the file /SYS/JOYPAD.CFG on the SD: the first change creates it, and if you delete it the factory keys come back.

## 9.7 WiFi Module (optional)

The WiFi module is an optional accessory based on an ESP32-C3 microcontroller that connects to the SD81 Booster and adds a file server accessible over WiFi: it lets you list, upload, download, delete and organise the content of the microSD card from the browser of a phone, tablet or computer, without removing the card from the interface.

|  |  |
|:----:|------------------------------------------------------------------|
| **ℹ** | *The WiFi module is not included by default with the SD81 Booster - it is an optional accessory installed separately. If your interface does not have it installed, this section does not apply.* |

**WiFi network configuration:**

For the module to connect to your network, create a text file named WIFI.CFG inside the SYS folder of the microSD card, with the network name on one line and the password on the next:

> MyWiFiNetwork
>
> MyPassword

You can add more than one network by repeating the same pattern (name, then password), one after another in the same file:

> HomeWiFi
>
> homepassword
>
> WorkWiFi
>
> workpassword

The module tries the networks in the order they appear, until it connects to the first one available - useful so you do not have to edit the file every time you move to a different location (up to 4 networks).

|  |  |
|:----:|------------------------------------------------------------------|
| **💡** | *Save the file as plain text, with no formatting. Networks must be 2.4GHz - the WiFi module is not compatible with 5GHz networks.* |

**Accessing the file server:**

With the module connected to your network, you need its address to reach it from a browser. There are several ways to find it, from most to least convenient:

**From the ZX81 itself (simplest, no other device needed):**

> LOAD THEN PRINT \"\*IP\"

Displays the module current IP address on screen.

**By name, without typing the IP:**

If your device supports mDNS (built in on macOS, iOS, Android and Linux), go directly to http://sd81booster.local

|  |  |
|:----:|------------------------------------------------------------------|
| **ℹ** | *On Windows, if you do not have any Apple software installed, the browser may not resolve \".local\" addresses. This is not required for anything else - you can just use LOAD THEN PRINT \"\*IP\" or the direct IP address instead.* |

**Alternative: router panel:**

You can also find the assigned IP address in the list of connected devices in your router administration panel (look for \"esp32\" or similar).

**Available functions:**

- List and browse the SD card content by folder.

- Upload files, including several at once or a whole folder (in desktop browsers).

- Download any file to the device you are browsing from.

- Delete files or folders.

- Create new folders.

**NTP time synchronization:**

The WiFi module can keep the interface\'s clock accurate by automatically syncing it with a time server (NTP) as soon as it connects to the network - useful if the RTC battery runs low or simply to avoid setting the date by hand.

To enable it, create a text file called NTP.CFG in the SYS folder of the microSD card:

> SERVER=pool.ntp.org
>
> MODE=SERVER
>
> UTCOFFSET=1
>
> DST=1

SERVER is the NTP server address. MODE=SERVER enables syncing (use MODE=LOCAL, or don\'t create the file, to keep it disabled). UTCOFFSET is the time difference from UTC, in hours (can be negative). DST adds one extra hour for summer time - it\'s a manual switch you flip yourself twice a year, just like any other clock.

You can also edit this configuration, and force an immediate sync, from the module\'s own web page (the \"NTP time settings\" link on the file server\'s front page).

**From BASIC, without needing the web page:**

- LOAD \*NTP - forces an immediate sync.

- LOAD \*NTP=\"server\" - changes the NTP server.

- LOAD \*NTP +n / LOAD \*NTP -n - sets the UTC offset, in hours.

- LOAD \*SUMMER / LOAD \*SUMMER STOP - turns summer time on or off.

|  |  |
|:----:|------------------------------------------------------------------|
| **ℹ** | *Syncing only happens once, at boot or when connecting to the network - it doesn\'t repeat periodically. If there\'s no network available or the server doesn\'t respond, the clock is left untouched.* |

**Updating the WiFi module firmware:**

The WiFi module can update its own firmware from the SD card, with no need to connect it to a computer. Copy the ESP32FW.BIN file (available in the project repository) to the root of the SD card - for example by uploading it through the file server itself - and restart the interface.

The name had an underscore up to version 1.6 (ESP32_FW.BIN). The ZX81 has no such character, so a file left half-way could not be deleted from the ZX81 itself. An older WiFi module still looks for the old name, but the updated interface hands it this same file: there is no need to rename it.

Everything can be updated in one go: copy firmware.bin, sd81.mcs and ESP32FW.BIN to the SD card and switch on. The new module waits up to 2 minutes for the interface to finish updating and then updates itself. A module older than 1.7 waits only 15 seconds: if that same start-up also updates the firmware and the FPGA, it does not get to see the file and will update on the next start-up (the file stays on the SD card).

During the update, the STAT LED blinks pink. If it finishes successfully, it turns solid green. If the process fails, the LED stays solid yellow - try again by copying the file once more.

|  |  |
|:----:|------------------------------------------------------------------|
| **⚠** | *Do not power off the interface or remove the SD card while the STAT LED is blinking pink.* |

**Initial / recovery programming (via USB):**

The module needs to be programmed over USB **the first time** (or if it stops responding and the SD card update above cannot run). After that, all further updates can use the SD card method described above.

This requires the **Arduino IDE** with ESP32 board support installed, selecting board **ESP32C3 Dev Module**. The exact board settings (upload speed, flash size, etc.) are documented in **FIRMWARE/README_update.md** in the project repository.

## 9.8 Telnet Terminal --- TELNET

TELNET is a terminal for connecting to BBSes and telnet servers from the ZX81, through the WiFi module. It shows 80 columns by 24 rows in Superfast mode, with the 256-character CP437 font and ANSI colours, and understands the control sequences BBSes use (ANSI and ADM-3A). It is in Software.zip, in the SD81/TOOLS/TELNET folder: copy the folder to the SD card and load the program:

> LOAD FAST \"TELNET.P\"

The terminal works like a Hayes modem: AT commands are typed on the terminal screen itself.

| Command | Effect |
|------------------------------------|------------------------------------|
| ATDT host:port | Connects to the server (for example ATDT bbs.example.org:23). Answers CONNECT or NO CARRIER. |
| ATH | Hangs up. |
| +++ | Goes back to command mode without hanging up (with one second of silence before and after). |
| ATO | Returns to the connection. |

**Special keys:**

| **Key** | **Action** |
|------------------------------------|------------------------------------|
| **ENTER + 0** | Exit: hangs up if connected and returns to BASIC. |
| **ENTER + 9** | Local echo on/off, for servers that don\'t echo what you type. |
| **ENTER + 8** | Colours: white on black (at start-up), green on black or yellow on blue. Colours set by the BBS are kept. |
| **SHIFT + 1** | ESC. |
| **SHIFT + ENTER, then a key** | CTRL + key. |
| **ENTER + key** | Symbols: the ones printed on the keys plus @ \\ \| \~ \` { } \[ \] \_ ! \# % &. |
| **SHIFT + 0 / SHIFT + 9** | DEL / backspace. |
| **SHIFT + 5/6/7/8** | Left, down, up and right arrows: send the ANSI sequences ESC \[ D/B/A/C, which is what BBSes understand. |

The keyboard is the same as in CP/M (see the CP/M keyboard table in Appendix I), except for the arrows. With local echo on, control codes are shown as \^X (\^\[ is ESC and \^C is CTRL + C). The terminal answers the server\'s telnet negotiation accepting only ECHO and SUPPRESS-GO-AHEAD, so BBSes don\'t show odd characters when you connect. It uses memory in blocks 4 and 5 (\$8000-\$97FF) for the screen, the colours and the font.

## 9.9 Network games

With the WiFi module (9.7), two SD81 Booster can play turn-based games over the internet, each at home and with no server of our own: both interfaces connect as clients to a public mailbox (an MQTT server) and send the moves through it. There are four games: Connect 4 (CONNECT4), chess (CHESS) and Scrabble (SCRABBLE), which are turn-based, and the sports games (SPORTS), which are played in real time; and a test chat (NETCHAT). They are in Software.zip, in the folders SD81/NETGAMES/CONNECT4, CHESS, SCRABBLE, SPORTS and NETCHAT. Copy the game\'s folder to the SD card and load its .B81 program, which is a small loader: it reads the .BIN with the game from the same directory, so the two files must be together.

To start a game, go into its folder and type, for instance, LOAD FAST \"CHESS.B81\" THEN GOTO 1, or pick the .B81 in the explorer (Appendix J).

You need the WiFi module with the network configured (/SYS/WIFI.CFG, see 9.7) and the FPGA with the Superfast modes. The debugger monitor is not needed.

**Starting a game:**

- New game (1): the program creates a room and shows its code, 10 characters long. Tell it to your opponent by any means. Whoever creates the room is player 1: in Connect 4 you start, in chess you play white, and in Scrabble player 1 starts and the language is chosen before the room is created. In the sports games you choose the game and its options.

- Join (2): type the code you were given (SHIFT+0 deletes) and ENTER. You are player 2.

- A room takes two players. A third person typing the code sees THE ROOM IS FULL and cannot enter; a code nobody created gives THERE IS NO SUCH ROOM.

- If you leave the game (0 or Q) or the network drops, you can come back with the same code from «join»: you get your place back and the game carries on where it was. If both dropped, the room is left empty and the program lets you choose which player you return as. If someone drops without saying goodbye, their place looks occupied for a minute or two, until the server notices.

- The two of you do not need to be connected at the same time: if the opponent is away, their last move waits in the mailbox and you get it when you return.

- When the game ends, ENTER offers another one to the opponent.

- Saving and carrying on another day: every time the game changes, the program saves it to a file in the game folder on the SD card (CONNECT4.SAV, CHESS.SAV or SCRABBLE.SAV). If you switch the ZX81 off, when you come back the menu offers «3 = CONTINUE SAVED GAME»: the program goes back into the same room with the same colour, and the game carries on where it was (in chess, with the clocks as they were: the time you spend away does not count). The two players do not need to be connected at the same time: each one only needs their saved game and the server to keep the other\'s last move until it is picked up. If the server has forgotten it, whoever comes back first sends their last move again. Starting another game, or joining another, replaces the saved one.

**Connect 4:**

The board is drawn in high resolution: 7 columns by 6 rows in blue, with player 1\'s counters in red and player 2\'s in yellow. The numbers 1 to 7 above the columns say which key drops the counter into each one. The counter that has just fallen is highlighted with a white background and, when someone wins, so are the four in a row. The panel on the right shows the room, your colour, whether the opponent is here and the last move. R resends the last move, in case the network failed. Q quits.

![](media/image6.png){width="2.6666666666666665in" height="2.0in"}

*Connect 4: the four red counters in the first column win (a capture of the real screen, at its size).*

**Chess:**

The game is drawn in high resolution (Superfast HiRes Spectrum): an 8×8 board with its coordinates, the last move highlighted in magenta, the king in check highlighted, and a panel with the room, your colour and the status. Each player sees the board from their own side: black sees it turned round. A move is typed as the origin square and the destination square, for example E2 E4, and ENTER; a key that does not fit in that position is not accepted, and SHIFT+0 deletes the last one. To promote, a fifth letter chooses the piece (Q queen, R rook, B bishop, N knight); without it, queen. 9 resends the last move and 0 quits. All the rules apply except threefold repetition: castling, en passant, promotion, check, checkmate, stalemate, insufficient material and the 50-move rule.

![](media/image7.png){width="2.6666666666666665in" height="2.0in"}

*Chess: the starting position (a capture of the real screen, at its size).*

**Chess clocks:**

When you create the room you choose each player\'s time: no clock, 5, 10, 15 or 30 minutes, with no increment. The other player inherits it when typing the code (it goes in its first letter: A no clock, B 5 minutes, C 10, D 15, E 30). Both clocks show in the panel; the clock of the player to move is yellow and red with 30 seconds or less. Whoever runs out of time loses (TIME OUT).

**Scrabble:**

Scrabble for two players, in English or Spanish. The ZX81\'s Z80 does everything: the rules, the scoring and the check of every word against a dictionary that lives on the SD card; there is no server that plays or checks anything. It loads like the other games (the .B81 program is a small loader that reads the .BIN in the same folder) and, besides the two game files, it needs the dictionary in that same folder (see «Scrabble dictionaries» below). If it is missing, the game warns with NO DICTIONARY FILE IN THE SD and does not let you play.

- **Language.** When you create the room (1) you choose 1 = ENGLISH or 2 = SPANISH. The language goes in the first letter of the room code (A English, B Spanish), so whoever joins has nothing to choose. The bag always holds 100 tiles (98 plus 2 blanks), with the official distribution and values of each language (table below).

- **The bag and the racks.** Both computers shuffle the same bag from a seed taken from the room code, and draw in the same order: no tiles are sent over the network, only the moves. So each program also knows which tiles the rival holds; the program does not show them, but they are not a secret from anyone who modifies the program. You play on trust, between friends who share the room code. «Another game» (ENTER at the end) shuffles again.

- **Your turn.** With the game running, the panel says YOUR TURN or RIVAL TURN. A move is one whole word placed in a row or a column, using the tiles of your rack and the letters already on the board. You type it in two ways, which can be mixed:

- **With the cursor.** The ZX81 arrow keys move a black frame over the board: 5 left, 6 down, 7 up, 8 right (with or without SHIFT). The frame is a hardware sprite (Appendix H) and it blinks, so it shows over any square without hiding the letters. 0 picks the starting square, and then 8 (rightwards) or 6 (downwards) picks the direction: a black arrow appears in the next square. Then you type the whole word, as it will end up on the board, and ENTER.

- **By typing it.** As in chess: column A-O, row 1-15 (A10, O15), R (right) or D (down) and the word: H8 R QUIZ and ENTER. If you type the square by hand, the cursor moves to it.

- **Deleting.** SHIFT+0 deletes the last key, back to moving the cursor again. A key that does not fit in that position is not accepted (a column that does not exist, a word that would run off the board\...). If a letter of the word is already on the board you type it just the same: H8 R QUIZ can use a Q that is already on H8 and place only U, I and Z.

- **The blank.** The white tile, worth 0 (shown as «?» in the rack). If you lack a letter and have a blank, the program uses it by itself. To spend it even though you have the letter, type a full stop before it (.A). On the board and in the rack the blank is drawn in blue ink.

- **Passing and exchanging.** P and ENTER pass. X followed by the tiles you want to exchange (1 to 7, with a full stop for the blank) and ENTER swaps them for others from the bag; at least 7 tiles must be in the bag. Passing and exchanging turn the cursor off.

- **What is checked.** Before sending the move, the program checks that you place tiles you own, that the first move covers the centre square (H8), that the others touch a tile on the board, that the word does not extend past its ends and that the word and every crossing word it forms are in the dictionary. If not, it does not send it and tells you why; there is no challenge, a move that is not valid is not made:

| **Message** | **Meaning** |
|-----------------------------------|-------------------------------------|
| **BAD POSITION OR LETTER** | a square or tile that does not exist, or a word that runs off the board |
| **YOU DO NOT HAVE THOSE TILES** | you place a tile you do not have (and no blank to replace it) |
| **LETTER DOES NOT MATCH THE BOARD** | a letter of the word clashes with the one already on that square |
| **PLACE AT LEAST ONE TILE** | the word only uses tiles that were already there |
| **THE WORD WOULD BE LONGER** | there are letters next to it before or after: the word would have to include them |
| **FIRST WORD MUST COVER THE CENTER** | the first move does not go through H8 |
| **THE WORD MUST TOUCH THE TILES** | the word touches no tile on the board |
| **XXXX IS NOT A WORD** | the word (the one that fails) is not in the dictionary |
| **XXXX (CROSSING) IS NOT A WORD** | a crossing word is not in the dictionary |
| **A WORD HAS 2 TO 15 TILES** | words of 2 to 15 tiles |
| **THE BAG HAS LESS THAN 7 TILES** | you cannot exchange |
| **IT IS NOT YOUR TURN / THE GAME IS OVER** | it is not your turn / the game has ended |
| **NETWORK ERROR: R RESENDS** | the network failed: the move is made locally; R sends it again |
| **FINISH THE MOVE FIRST** | ENTER with the move half typed (the word is missing, or has a single tile) |

- **Scoring.** The official one: each tile is worth what the table says, a double or triple letter (cyan and blue) multiplies only the tile you have just placed, a double or triple word (magenta and red, and the centre, which is double) multiplies the whole word, and the main word and all the crossing ones are counted. The blank is worth 0. Using all 7 tiles of the rack in one move gives 50 extra points. The game ends when a player runs out of tiles with the bag empty (they gain the value of the tiles the other still holds, and the other loses it) or after six passes or exchanges in a row (each subtracts the value of their rack). Whoever has more points wins; the panel says YOU WIN, THE RIVAL WINS or DRAW.

- **The screen.** High resolution (Superfast HiRes Spectrum). On the left, the 15×15 board with the letters A-O along the top and the numbers 1-15 down the side; the centre carries a star. The special squares are coloured, with the key in the panel: DL (double letter) cyan, TL (triple letter) blue, DW (double word) magenta and TW (triple word) red. The tiles are white; those of the last move (yours or the rival\'s) are highlighted in yellow. Below, your rack with the value of each tile, and on the right the panel: your points (YOU) and the rival\'s (RIVAL), the tiles left in the bag (BAG), whose turn it is, the last move with its author and points (LAST MOVE), the colour key, the room code and Q = QUIT. At the bottom, the status, the warnings, the help for the key that is due and what you are typing.

![](media/image8.png){width="2.6666666666666665in" height="2.0in"}

*Scrabble: a game in progress, with the cursor and the last move in yellow (capture of the real screen, at its size).*

- **Spanish.** Spanish is played with traditional Spanish Scrabble: CH, LL and RR are a single tile (they cannot be made with C+H, L+L or R+R) and Ñ is another. When typing, C H, L L and R R join into one tile by themselves (deleting the H leaves the C alone) and the 1 key is the Ñ. On the board and in the rack they are drawn with their own symbol (CH, LL, RR and Ñ take one square). There is no K or W in the bag. The dictionary does not distinguish accents.

- **Keys.** With nothing typed: 5 6 7 8 move the cursor, 0 picks the square, R resends the last move if the network failed, Q quits (the digits are the arrows and the board rows, which is why these two commands are letters), and ENTER proposes another game when the current one has ended. P passes and X exchanges tiles.

- **Saving and carrying on another day.** As in the other games: the program saves the game to SCRABBLE.SAV (about 400 bytes) in the game folder, and the menu offers «3 = CONTINUE SAVED GAME». To continue it you need the dictionary of the game\'s language.

**Tile distribution and values in Scrabble:**

| **English (98 + 2 blanks)** | **Spanish (98 + 2 blanks)** |
|------------------------------------|------------------------------------|
| **1 point: A×9 E×12 I×9 O×8 N×6 R×6 T×6 L×4 S×4 U×4** | 1 point: A×12 E×12 O×9 I×6 S×6 N×5 R×5 U×5 L×4 T×4 |
| **2 points: D×4 G×3** | 2 points: D×5 G×2 |
| **3 points: B×2 C×2 M×2 P×2** | 3 points: B×2 C×4 M×2 P×2 |
| **4 points: F×2 H×2 V×2 W×2 Y×2** | 4 points: F×1 H×2 V×1 Y×1 |
| **5 points: K×1** | 5 points: CH×1 Q×1 |
| **8 points: J×1 X×1** | 8 points: J×1 X×1 LL×1 Ñ×1 RR×1 |
| **10 points: Q×1 Z×1** | 10 points: Z×1 |
| **blank ×2: 0 points** | blank ×2: 0 points |

**Scrabble dictionaries:**

Scrabble needs one dictionary per language in the game folder, with these exact names: DICTEN.DIC (English, 2.6 MB) and DICTES.DIC (Spanish, 9.7 MB). They are not included: they are generated once with the TOOLS/make_dict.py script of the repository from public word lists, which you have to download from their source (check their terms of use):

- **English:** the ENABLE list (public domain), https://github.com/dolph/dictionary (enable1.txt).

- **Spanish:** the official FISE-2 and FILE 2017 lists, collected at https://github.com/kamilmielnik/scrabble-dictionaries/tree/master/spanish (fise-2.txt, file-2017.txt; they include conjugated forms and plurals). That repository declares no licence for them, which is why this project does not redistribute them.

With Python 3, from a folder containing the downloaded lists:

> python make_dict.py enable1.txt DICTEN.DIC
>
> python make_dict.py \--lang es fise-2.txt DICTES.DIC

Then copy the .DIC files to the game folder on the SD card. The full instructions, with the commands to download the lists, are in EXAMPLES/NETGAME/DICCIONARIOS.md. Each word is looked up with a binary search directly on the SD card: about 20 accesses and 40 milliseconds per word, so a move with several crossing words is checked in under half a second.

**Real-time sports (SPORTS):**

A single program with the sports of the 1970s tennis consoles (the AY-3-8500 chip), for two players over the network and with no turns: the ball moves every frame and is drawn with the hardware sprites (Appendix H). It loads like the other games (SPORTS.B81 and SPORTS.BIN in the same folder) and needs no other file.

- **Tennis:** one paddle per player and the net.

- **Hockey:** two paddles per player, the forward and the goalkeeper, which move together; the end walls bounce except at the goal, a 96-pixel gap, where it is a goal.

- **Squash:** a wall on the right; the two players take turns returning the ball.

- **Practice:** one player and no network: it counts the run of hits and the best run.

![](media/image9.png){width="3.2in" height="2.4in"}

*SPORTS in Practice mode*

- **Options.** before creating the room you choose the game and the options: normal or small paddles, slow or fast ball, soft or wide angles. They travel in the first letter of the room code (A Tennis, B Hockey, C Squash, plus the options), so whoever joins has nothing to choose.

- **Keys and rules.** Q and A (or the joystick) move the paddle; P shows the ping in milliseconds, and X quits. Whoever reaches 15 points wins; whoever lost the point serves. At the end, ENTER proposes another game (decided by whoever created the room).

- **How it works.** the ball belongs to whoever receives it: the player it is heading towards decides with their paddle whether it is returned, bounces or scores, without waiting for the network; the other one sees the hit a moment later. With a slow connection this shows as a small delay in what the rival does, never as a hit that is disputed.

**Test chat (NETCHAT):**

A minimal chat to test the network between two interfaces: one picks new room, the other joins with the code, S sends a line and Q quits.

Note: the moves travel unencrypted through a public MQTT server, signed with a key derived from the room code. That stops a stranger from injecting moves, but it does not hide them: do not send anything sensitive. To write your own game, see Appendix M.

## 9.10 Bluetooth mouse, keyboard and gamepad

With the WiFi module (9.7), the SD81 Booster can use a mouse (LOAD \*MOUSE), a keyboard (LOAD \*KEYB) and a game controller (LOAD \*PAD) over Bluetooth Low Energy (BLE), all three at the same time. The keyboard types into the ZX81 like its own keyboard, the gamepad acts as a joystick for the classic games, and the mouse is read by the programs that support it. Each device is paired only once: the interface remembers it and reconnects by itself every time you switch it on.

- The WiFi module is required: the Bluetooth is provided by its ESP32. Without the module, the commands are accepted but do nothing.

- Only Bluetooth Low Energy (BLE) works: the ESP32-C3 has no classic Bluetooth. Examples that work: Logitech Pebble Keys 2 K380s, POP Keys and MX Keys keyboards, modern battery-powered BLE mice, the Amazon Luna controller and Xbox Wireless controllers with firmware 5.x or later. The original K380, PlayStation and Switch controllers, almost all 8BitDo devices and mice with their own 2.4 GHz USB receiver do not work. To find out whether a device is BLE, the nRF Connect phone app shows it with the HID service (0x1812).

- One device of each type is stored (mouse, keyboard and gamepad) and all three can be connected at once; pairing another of the same type replaces the previous one.

- With all three connected, the module is tight on memory and radio (WiFi and Bluetooth share the antenna): the module\'s web page works, but a little slower.

- The keyboard and the gamepad are switched off from the factory: you have to pair them once.

### 9.10.1 Pairing and commands

1.  Put the device in pairing mode: on a mouse it is usually a button on the underside (the LED blinks); on Logitech keyboards, hold down for 3 seconds the key of an Easy-Switch channel; on the Luna controller, its pairing button.

2.  Type LOAD \*MOUSE THEN NEW (or LOAD \*KEYB THEN NEW, or LOAD \*PAD THEN NEW). A 60-second pairing window opens.

3.  Wait a couple of seconds and check the status with LOAD \*MOUSE (or \*KEYB, or \*PAD): it should say PAIRING \...S and, when it finds the device, CONNECTED.

4.  If the keyboard asks for a passkey, LOAD \*KEYB shows PASSKEY 123456: type those six digits on the keyboard itself, followed by Enter, within 30 seconds. The passkey is the same in every attempt of that window.

A new device is only accepted while the window is open, and only if it is in pairing mode and of the right type: a phone or your neighbour\'s mouse do not pair by themselves, and a keyboard does not enter as a mouse or vice versa. Once paired it is stored: when you switch on the ZX81, or when the device wakes up (by pressing a key or moving the gamepad), it reconnects by itself within a few seconds.

All three commands accept the same orders (replace \*XXX with \*MOUSE, \*KEYB or \*PAD):

| **Command** | **What it does** |
|----------------------------------|--------------------------------------|
| **LOAD \*XXX THEN NEW** | Pairs a new device (60 s window). It replaces the stored one: it forgets it, with its keys |
| **LOAD \*XXX THEN RUN** | Connects now to the stored one (and enables it) |
| **LOAD \*XXX THEN CLEAR** | Unpairs: forgets the stored device and its keys (only its own: the other two stay paired) |
| **LOAD \*XXX THEN STOP or LOAD \*XXX STOP** | Disconnects it and it does not connect again until THEN RUN |
| **LOAD \*XXX** | Shows the status on screen |
| **LOAD \*XXX TO A\$** | Stores the status in the string variable A\$ (16 characters, padded with spaces) |

The orders do not wait for the result: the WiFi module picks them up within half a second. To see what happened, wait a second and look at the status.

**Statuses shown by the command:**

| **Text** | **Meaning** |
|------------------------|-----------------------------------------------|
| **CONNECTED** | The device is connected |
| **PAIRING 45S** | The pairing window is open (the seconds left) |
| **PASSKEY 123456** | The keyboard is waiting for that passkey, which is typed on the keyboard itself |
| **SEARCHING** | One is stored and is being looked for: switch it on, or bring it closer |
| **DISABLED** | One is stored but it is stopped (THEN STOP); THEN RUN enables it again |
| **NO MOUSE / NO KEYBOARD / NO GAMEPAD** | None is stored: pair one with THEN NEW |
| **NO WIFI MODULE** | The WiFi module did not answer (switched off or not installed) |

Example, waiting for the mouse to be ready before going on:

10 LOAD \*MOUSE TO A\$

20 IF A\$(TO 9)\<\>\"CONNECTED\" THEN GOTO 10

30 PRINT \"MOUSE READY\"

(A\$ is always 16 characters long; that is why only A\$(TO 9) is compared.)

If it does not connect: check that the device is in pairing mode and has a battery (or that it is BLE: see above), and repeat THEN NEW. If the stored one does not answer, press a key or move the gamepad to wake it up and, if it stays at SEARCHING, THEN CLEAR and pair it again. After switching the device off and on, or if it goes out of range, it reconnects by itself in a few seconds.

### 9.10.2 The mouse

The programs that support it read its position and buttons; the program sees it as a 256 x 192 pixel cursor. With the examples in EXAMPLES/MOUSE:

- MOUSETEST: a small drawing program in assembly. The left button draws, the right one erases and any key exits.

- MOUSEBLE: a BASIC menu to pair, connect, forget, enable, stop and see the status.

- SOLITARIO (13.8): the Klondike solitaire, played entirely with the mouse.

- SCUMM (13.9): Maniac Mansion, Zak McKracken, Indiana Jones and Monkey Island use the mouse if it is connected, and the keyboard keeps working at the same time.

How programs read it is described in Appendix N.

### 9.10.3 The keyboard

With a Bluetooth keyboard you type into the ZX81 as with its own keyboard, and its keys are added to those of the ZX81 keyboard and to those of the web page\'s virtual keyboard.

**Two modes.** In text mode (the default, for typing BASIC) every key you press goes into a queue and is passed to the ZX81 one at a time (60 ms down and 40 ms up), because the ZX81 ROM does not accept two keys at once: this way no letters are lost when you type fast. In game mode the keyboard is passed as it is, with several keys at once (for games); each press lasts at least 40 ms. The mode is changed with LOAD \*KEYB TEXT and LOAD \*KEYB GAME, with Ctrl+Alt+Space, or from the web console. The mode is stored and kept when you power off.

**Layout.** LOAD \*KEYB ES (the default) or LOAD \*KEYB US choose how the signs that are not letters or digits are translated: according to the Spanish or the English layout. It is stored in the WiFi module and kept when you power off.

**Key translation:**

- Letters, digits, Space and Enter (NEW LINE) go by position, as on a ZX81 keyboard. Shift = SHIFT, also with them: Shift+P is the quote (\"), Shift+1 is EDIT, Shift+2 is AND, Shift+Enter is FUNCTION and Shift+Space is £. In K mode, P gives PRINT, as on the machine.

- The remaining PC signs (: ; ? / , ( ) \$ \" \< \> - + = \* .) go by character to their ZX81 combination, and \^ to the power sign (two asterisks). In the Spanish layout, \" \$ ( ) = / are on the digits on the PC: those keys give what the ZX81 has there (AND, TO\...), and those signs are typed in their ZX81 place (Shift+P, U, I, O, L, V) or, the slash /, on the numeric keypad.

- Backspace and Delete = RUBOUT. The cursor keys = SHIFT+5, 6, 7 and 8 (in game mode, 5, 6, 7 and 8 without SHIFT, as games read them). Esc = BREAK (Space). F1 = EDIT, F2 = FUNCTION and F3 = GRAPHICS. With Ctrl, Alt or AltGr held down, in text mode the key types nothing.

### 9.10.4 The gamepad

**As keys** (the default; it is what the classic games use): the D-pad or the left stick (past half its travel) give the four directions and the buttons give keys. It is independent of the DB9 joystick, and with nothing configured:

| **Gamepad**             | **Key**                      |
|-------------------------|------------------------------|
| **D-pad or left stick** | The directions of LOAD \*JOY |
| **A and B**             | The fire key of LOAD \*JOY   |
| **START (Menu)**        | NEW LINE                     |
| **The rest**            | None                         |

**LOAD \*PAD \"string\"** assigns a key to each position, separately from the DB9 joystick. One character per position, in this order: UP, DOWN, LEFT, RIGHT, A, B, X, Y, LB, RB, LT, RT, SELECT, START, L3, R3, HOME (up to 17; if the string is shorter, the rest does not change).

- Each character is written as in LOAD \*JOY (letter, digit, full stop, \< = NEW LINE, \* = SHIFT); in addition, a space = the SPACE key.

- The hyphen - = no key, and the equals sign = the same as LOAD \*JOY (its direction, or the fire key on a button).

- LOAD \*PAD \"\" goes back to the defaults. More than 17 characters or an invalid one gives error B.

- Example: LOAD \*PAD \"QAOPMM\--\<\" sets up Q, down A, left O, right P, A and B = M, X and Y none and LB = NEW LINE.

**Buttons.** On the Amazon Luna controller: A, B, X, Y, LB, RB, LT and RT (analogue triggers); the circle button, to the left of the Luna button, is SELECT; Menu (≡) is START; clicking the sticks is L3 and R3; and the Luna button is HOME. The microphone button gives no key. Xbox Wireless controllers follow the same numbering (View = SELECT, Menu = START).

New programs can read the buttons, the two sticks and the triggers directly (Appendix N).

### 9.10.5 Web console and common problems

From the WiFi module\'s web console (the /debug page), if you do not want to use BASIC:

| **Order** | **What it does** |
|-----------------------------|-------------------------------------------|
| **esp ble** | Status of the three (and the free memory of the ESP32) |
| **esp ble mouse, kbd or pad** | Status of one, with its history |
| **esp ble mouse, kbd or pad pair \[s\]** | Pairs a new one (window of s seconds, from 10 to 300; 60 by default) |
| **esp ble mouse, kbd or pad connect, forget, on or off** | Connect to the stored one, forget it, enable it or stop it (it is stored) |
| **esp ble kbd text or game** | Keyboard mode |
| **esp ble kbd layout es or us** | Keyboard layout (it is stored) |
| **esp ble crash and esp ble sniff** | Diagnostics: last failure of the module\'s program and the BLE advertisements heard around |

**Common problems:**

- It does not appear when pairing (PAIRING to the end): the device is not in pairing mode, or it is not BLE.

- The keyboard asks for a passkey and does not pair: it has to be typed on the keyboard itself, with Enter, in under 30 seconds; esp ble kbd gives the reason for the last failure.

- Lost or repeated letters when typing fast: use text mode (LOAD \*KEYB TEXT).

- A game does not respond to two keys at once: use game mode (Ctrl+Alt+Space).

# 10. Sound

The SD81 Booster incorporates an AY-3-8910/12 sound chip emulator, the same used by computers such as the ZX Spectrum 128K or Amstrad CPC. This allows playing music with up to three independent voices, plus noise and envelope effects.

## 10.1 PLAY Command --- Music with the AY chip

The PLAY command allows playing music directly from BASIC using a text string that describes the notes, duration, tempo and other parameters. It supports up to three simultaneous voices (AY channels A, B and C).

**Basic syntax:**

> LOAD \*PLAY \"string1\"
>
> LOAD \*PLAY \"string1\",\"string2\",\"string3\"

Each string corresponds to one voice. Between one and three strings can be used simultaneously.

**Simple example --- melody in one voice:**

> LOAD \*PLAY \"T120O4N5C5E5G9C\"

This plays the notes C, E, G, and C (C major chord) at 120 beats per minute in octave 4 (the N separates the octave number from the duration number).

### Notes

Notes are written with the letters C D E F G A B. They can be modified with:

- = before the note: raises it a semitone (sharp). Example: =F is F sharp.

- \$ before the note: lowers it a semitone (flat). Example: \$E is E flat.

- Sharps and flats do not cross into the neighbouring octave: =B sounds like B, and \$C like C.

- Letter in normal video: plays the note in the current octave.

- Letter in inverse video (SHIFT + 9 over the letter): plays the same note one octave higher, without changing the active octave. It is the equivalent of upper case on the ZX Spectrum.

- £ (SHIFT + SPACE): a rest (silence).

### Duration

A number from 1 to 12 before a note sets its duration from that point on. If none is given, the duration is 4 (dotted quaver). Values 10, 11 and 12 (triplets) apply only to the next three notes; the previous duration then returns.

| **Value** | **Name**   | **Duration at 60 bpm** |
|-----------|------------|------------------------|
| **1**     | Semiquaver | 0.25 s                 |
| **3**     | Quaver     | 0.5 s                  |
| **5**     | Crotchet   | 1 s                    |
| **7**     | Minim      | 2 s                    |
| **9**     | Semibreve  | 4 s                    |

### Tempo

T\<number\> sets the tempo in beats per minute (bpm), between 60 and 240. The default is 120. The change applies to all three voices, whichever string it is written in.

> LOAD \*PLAY \"T180N5C5E5G\"

### Octave

O\<number\> selects the octave, from 0 (very low) to 8 (very high). The default octave is 4.

> LOAD \*PLAY \"O3N5CO4N5CO5N5C\"

### Repeats

- ( \... ) repeats a section one more time.

- ) without a matching ( repeats the whole string indefinitely.

- H stops the PLAY command even if some voices are looping forever.

> LOAD \*PLAY \"(5C5E5G)H\",\"3C)\"

The second voice, which ends in ), repeats forever until the H in the first one stops everything. Warning: a string containing only ), with no note at all, hangs the interface.

### Volume effects (envelope)

W\<number\> (0 to 15) turns on the AY envelope with that shape for the channel (see the table in Appendix A), and U turns it off: the channel goes back to the volume set with V. X\<number\> sets the envelope speed (0--65535; the higher the value, the slower).

| **ℹ** | *For a complete description of all parameters, including envelope effects and noise mode, see Appendix A of this manual.* |
|------|------------------------------------------------------------------|

## 10.2 VGM Player --- Background Music

The SD81 Booster can play VGM (Video Game Music) format files in the background while the ZX81 runs any other program. This allows adding music to your own programs without using any CPU time.

| **ℹ** | *Only VGM files containing data from the AY-3-8910 or AY-3-8912 chip are supported. VGMs with other sound chips are not supported.* |
|------|------------------------------------------------------------------|

**Prepare a VGM file:**

> LOAD \*VGM \"MUSIC\"

Loads the MUSIC.VGM file from the SD and prepares it for playback, without starting it yet.

**Start playback:**

> LOAD \*VGM THEN RUN

**Pause and resume:**

> LOAD \*VGM THEN PAUSE
>
> LOAD \*VGM THEN CONT

**Stop playback:**

> LOAD \*VGM THEN STOP

**Activate loop mode** (music restarts when it ends):

> LOAD \*VGMLOOP

**Disable loop mode:**

> LOAD \*VGMLOOP STOP

| **ℹ** | *THEN, RUN, CONT, PAUSE y STOP they are BASIC tokens of the ZX81, they are not written letter by letter.* |
|------|------------------------------------------------------------------|

**Typical usage example in a BASIC program:**

> 10 LOAD \*VGM \"MUSIC\"
>
> 20 LOAD \*VGMLOOP
>
> 30 LOAD \*VGM THEN RUN
>
> 40 REM \-\-- program continues while music plays in background \-\--

## 10.3 PEG Effects Generator --- Programmable Sound Effects

The PEG (Programmable Effects Generator) is a small virtual machine integrated in the interface that executes sound effect programs completely independently of the Z80, without consuming any ZX81 CPU time.

The PEG accesses the AY chip registers directly and has up to three parallel execution threads, allowing several effects to play simultaneously.

| **ℹ** | *The PEG is primarily aimed at developers. To create PEG programs it is recommended to use the PEG assembler included in the project repository. For a complete description of the instruction set, see Appendix B.* |
|------|------------------------------------------------------------------|

**Loading a PEG Program in Memory:**

> LOAD \*PEG \<address\>,\"\<hexadecimal\>\"

Where \<address\> is the position in PEG memory (0--255) and \<hexadecimal\> is the instruction sequence in hexadecimal format. Each instruction occupies 4 hexadecimal characters (2 bytes).

**Start a PEG thread:**

> LOAD \*PEG THEN RUN \<thread\>,\<address\>

Where \<thread\> is the thread number (0, 1 or 2) and \<address\> is the start address of the PEG program.

**Stop, pause, and resume a thread:**

> LOAD \*PEG THEN STOP \<thread\>
>
> LOAD \*PEG THEN PAUSE \<thread\>
>
> LOAD \*PEG THEN CONT \<thread\>

**Loading a PEG program from the SD (LOAD \*PEB):**

In addition to inline loading with a hexadecimal string, it is possible to load a compiled PEG program directly from a binary file on the SD:

> LOAD \*PEB \<address\>,\"\<name\>\"

Where \<address\> is the start position in PEG memory (0--255) and \<name\> is the filename on the SD. The file must have the .PEB extension (PEG binary); if no extension is specified, the interface adds it automatically.

**Example:**

> LOAD \*PEB 0,\"EFECT\"
>
> LOAD \*PEG THEN RUN 0,0

This example loads the file EFECT.PEB into PEG memory from position 0 and starts thread 0 from that same address.

| **ℹ** | *The .PEB file is the result of assembling a .PEG source with the peg.py assembler, a Python script included in the EXAMPLES/PEG/ folder of the project repository. To compile: python peg.py efect.peg* |
|------|------------------------------------------------------------------|

## 10.4 Speech Synthesis --- SAY Command

The SD81 Booster incorporates a speech synthesiser that can reproduce English phrases directly from BASIC. The synthesiser is based on the phonemes of the SP0256 chip, a speech synthesiser widely used at the time in classic interfaces such as the Currah MicroSpeech for the ZX Spectrum or The Voice for the Videopac G7000/Odyssey 2.

**Syntax:**

> LOAD \*SAY \"STRING\"

The synthesiser analyses the text string and attempts to build the pronunciation by combining English phonemes. The text should be written in English, in uppercase.

**Examples:**

> LOAD \*SAY \"HELLO WORLD\"
>
> LOAD \*SAY \"ZX81 COMPUTER\"
>
> LOAD \*SAY \"ERROR 5\"

Numbers are read in English automatically, from zero to billions.

### Background Playback

By default, the CPU waits for the voice to finish before continuing program execution. If a \* is prepended to the start of the string, playback continues in the background and the ZX81 keeps executing BASIC.

> LOAD \*SAY \"\*HELLO WORLD\"

| **ℹ** | *It is not possible to add custom sounds or phonemes. The available phoneme set is fixed in the microcontroller\'s internal memory.* |
|------|------------------------------------------------------------------|

### How the synthesiser works

The synthesiser decomposes text from left to right, always looking for the longest possible match in its internal dictionary. Recognised words sound better than letter-by-letter phonetic decomposition.

Spaces and punctuation produce pauses of increasing length: a space produces a short pause, a comma a medium pause, and a semicolon or colon a long pause.

| **💡** | *To improve the pronunciation of unrecognised words, write them phonetically in English. For example, SINCLAIR may sound better as SINCLER. See Appendix C for the complete word dictionary and available phonemes.* |
|------|------------------------------------------------------------------|

# 11. Memory Management

The SD81 Booster incorporates up to 512 KB of RAM, far above the original 1 KB of the ZX81 or conventional memory expansions. This memory is managed via a memory mapper that divides both the Z80 address space and the interface RAM into 8 KB blocks and pages.

For most BASIC programs it is not necessary to manage memory manually: the interface configures it automatically on boot and the ZX81 BASIC can use the available RAM directly.

## 11.1 Basic Concepts: Blocks and Pages

The Z80 address space (64 KB) is divided into 8 blocks of 8 KB each:

| **Block** | **Address range** | **Typical use**                        |
|-----------|-------------------|----------------------------------------|
| **0**     | 0000--1FFF        | ZX81 ROM (read-only)                   |
| **1**     | 2000--3FFF        | Interface extension ROM                |
| **2**     | 4000--5FFF        | Main RAM / screen                      |
| **3**     | 6000--7FFF        | Main RAM                               |
| **4**     | 8000--9FFF        | Extended RAM                           |
| **5**     | A000--BFFF        | Extended RAM                           |
| **6**     | C000--DFFF        | Mirror of block 2 (required for video) |
| **7**     | E000--FFFF        | Mirror of block 3 (required for video) |

The 512 KB of RAM are divided into 64 pages of 8 KB. Each block can point to any of these 64 pages, allowing access to all the memory simply by changing which page is assigned to each block.

| **⚠** | *Blocks 6 and 7 must be kept as mirrors of blocks 2 and 3 respectively for the ZX81 video system to work correctly. Modifying them without bearing this in mind may cause screen corruption or system instability.* |
|------|------------------------------------------------------------------|

## 11.2 MAP Command --- Assign pages to blocks

To assign a memory page to a given block:

> LOAD \*MAP \<block\>,\<page\>

Where \<block\> is a number from 0 to 7 and \<page\> is a number from 0 to 63.

To read which page is currently assigned to a block:

> LOAD \*MAP \<block\> TO \<variable\>

**Example --- map block 4 to page 10:**

> LOAD \*MAP 4,10

From that point on, any read or write to addresses 32768--40959 will access page 10 of the RAM.

**Example --- read the page assigned to a block:**

> 10 LOAD \*MAP 4 TO A
>
> 20 PRINT \"Block 4 points to page \";A

| **ℹ** | *For a complete reference of the paging system, including 512 KB full paging mode and use from machine code, see Appendix D of this manual.* |
|------|------------------------------------------------------------------|

## 11.3 MC45 Mode --- Machine Code in Blocks 4 and 5

By design of the ZX81 hardware, machine code instructions located in blocks 4 and 5 (addresses 32768--49151) are executed incorrectly: opcodes in the ranges 00h--3Fh and 80h--BFh are replaced by NOP, preventing normal code execution in that region.

MC45 mode (Machine Code 4 and 5) deactivates this limitation, allowing any Z80 instruction to be executed in that memory area.

**Activate MC45 mode:**

> LOAD \*MC45

**Deactivate it:**

> LOAD \*MC45 STOP

| **⚠** | *MC45 mode is implemented by forcing the Z80\'s /HALT pin to zero intermittently and during very brief time intervals, keeping the load on that pin at low levels and making it safe in practice. The interface already includes an internal 680Ω resistor for protection.* |
|------|------------------------------------------------------------------|

## Extending MC45 to blocks 6 and 7

By default, MC45 only covers blocks 4 and 5 (addresses 32768-49151): in native ZX81 video, the screen is generated by jumping to D_FILE+\$8000 and executing NOPs until a real HALT is found (D_FILE itself, in its high mirror), and that address never falls within blocks 4/5 under normal use, so executing real code there is safe.

In the Superfast modes (text, native HiRes or Spectrum HiRes) the video is generated entirely by hardware, without the CPU ever having to "execute" D_FILE --- so, with your own code, it could also be safe to execute in blocks 6 and 7 (49152-65535). The SD81 Booster lets you enable this extension with an independent register:

> POKE 2062, 170 : REM extends MC45 to blocks 6 and 7 as well
>
> POKE 2062, 85 : REM back to the usual restriction (blocks 4 and 5 only)

For this to have any effect, LOAD \*MC45 must also be active; this register only adds blocks 6 and 7 to the area where MC45 already acts, it does not replace it.

| **⚠** | *In the default block mapping (without RAM48 enabled), blocks 6 and 7 are a physical mirror of blocks 2 and 3 --- i.e. of the memory where the system variables, the BASIC program, the stack and the real D_FILE live. Enabling this extension while blocks 6/7 are still that mirror hangs the system as soon as a Superfast mode is enabled, even with FAST. Only enable it after remapping blocks 6 and/or 7 (with MAP) to free SRAM pages dedicated exclusively to your own code.* |
|------|------------------------------------------------------------------|

## 11.4 Boot with Alternative ROM

The SD81 Booster allows booting with a different ROM than the standard ZX81 ROM without needing to use any command. Simply place one or more ROM files in the /SYS/ folder on the SD card with names /SYS/0.ROM through /SYS/9.ROM.

**To boot with an alternative ROM:**

8.  Hold down the number corresponding to the desired ROM file while powering on the ZX81.

9.  Release the key: the alternative ROM is loaded as soon as you let go.

| **💡** | *This feature is very useful for testing alternative or modified ROMs without reprogramming any chip. The standard ZX81 ROM always loads if no key is pressed during boot.* |
|------|------------------------------------------------------------------|

## 11.5 User-Definable Characters (128C / 64C / 256C)

By default, the ZX81 has 64 characters defined by the ROM. The SD81 Booster allows you to expand this set to 128 characters, all of which are completely redefinable, by writing to the memory area between addresses 15360 and 16383 (3C00h--3FFFh).

**Activate 128-character mode:**

> LOAD \*128C

**Return to standard 64-character mode:**

> LOAD \*64C

**Activate 256-character mode:**

> LOAD \*256C

This mode only works in Superfast text mode. It extends the set to 256 characters, all redefinable, in the memory area between addresses 14336 and 16383 (3800h--3FFFh) --- twice the space of 128-character mode, aligned to 2K instead of 1K. As with 128C, the whole block is preloaded with the ROM character set at boot, so enabling the mode without having redefined anything does not change what is shown on screen. Activating \"128C\" or \"64C\" disables \"256C\".

With 256-character mode active, the Chroma mode 0 colour table (indexed by character code) also grows from 1K to 2K (\$C000-\$C7FF, 49152--51199), so each of the 256 codes gets its own colour entry. Mode 1 (attribute file) is unaffected \-- it is indexed by screen position and already works the same with 128 or 256 characters.

| **ℹ** | *In 128-character mode, the upper 64 characters are automatically shown in inverse video by the hardware. To display them in normal video you must store the inverted graphic in the corresponding position.* |
|------|------------------------------------------------------------------|

If you need to restore the original character set after modifying it:

> LOAD \*LDIR 7680,15360,512
>
> LOAD \*LDIR 7680,15872,512

| **ℹ** | *Activating 128-character mode is incompatible with the HRG internal character generator. Both modes cannot be active simultaneously.* |
|------|------------------------------------------------------------------|

### Example: Spectrum-style start screen

The following program illustrates the use of 128-character mode to load an alternative character set from the SD and display a screen in ZX Spectrum style:

> 5 LOAD \*128C
>
> 20 LOAD FAST \"SPEC-81-128.BIN\" CODE 15360
>
> 30 CLS
>
> 35 POKE 16418,0
>
> 40 PRINT AT 23,1;CHR\$ 8;\" 1982 S\[INCLAIR\] R\[ESEARCH\] L\[TD\].\"
>
> 45 POKE 16418,2
>
> 50 IF INKEY\$=\"\" THEN GOTO 50

| **ℹ** | *Texts in brackets indicate inverse video: S\[INCLAIR\] means the S is normal and INCLAIR is in inverse video; R\[ESEARCH\] means R is normal and ESEARCH is in inverse video; L\[TD\] means L is normal and TD is in inverse video. To enter inverse video characters press SHIFT + 9 before each character. CHR\$ 8 corresponds to the ZX81 grid graphic character (code 8, the © symbol in the Spectrum character set).* |
|------|------------------------------------------------------------------|

**Line by line explanation:**

- Line 5: activates 128-character mode.

- Line 20: loads the file SPEC-81-128.BIN from the SD at address 15360 (3C00h), the user-definable character area. This file contains the ZX Spectrum character set. It is not on the SD card: it is in EXAMPLES/P of the repository (spec-81-128.bin) and has to be copied.

- Line 30: clears the screen.

- Line 35: sets the system variable DF_SZ (address 16418), the number of lines of the lower part of the screen, to 0, so that the last two lines can be written.

- Line 40: prints on line 23 the Spectrum copyright message, using CHR\$ 8 as the © symbol and the signature words in inverse video.

- Line 45: leaves 2 lines in the lower part again.

- Line 50: waits indefinitely for any key press.

# 12. Advanced BASIC Extensions

This section covers additional BASIC extension commands of the SD81 Booster oriented primarily towards programming: string manipulation, memory access, input/output port communication, and directory access from a program.

## 12.1 String Manipulation

**Invert characters in a string (\*INV):**

Inverts bit 7 of all characters in a string variable, turning normal characters into inverse and vice versa:

> LOAD \*INV A\$

String slices are also supported:

> LOAD \*INV A\$(2 TO 7)

**Force inverse video on a string (\*BOLD):**

Forces bit 7 of all characters in a string variable to 1, putting all characters in inverse video:

> LOAD \*BOLD A\$

| **💡** | *To put characters in normal video from an inverse string, first apply \*BOLD and then \*INV to invert the result.* |
|------|------------------------------------------------------------------|

## 12.2 Memory Block Copy and Fill

**Copy a memory block in ascending order (\*LDIR):**

> LOAD \*LDIR \<source\>,\<dest\>,\<length\>

Copies \<count\> bytes from \<source\> to \<dest\> in ascending order. Equivalent to the Z80 LDIR instruction.

**Copy in descending order (\*LDDR):**

> LOAD \*LDDR \<source\>,\<dest\>,\<length\>

Same as \*LDIR but in descending order. Equivalent to the Z80 LDDR instruction.

| **ℹ** | *When source and destination overlap, the copy order matters: use \*LDIR if the destination is before the source in memory, and \*LDDR if it is after, to avoid data being overwritten during the copy.* |
|------|------------------------------------------------------------------|

**Loading Hexadecimal Data into Memory (\*HEX):**

> LOAD \*HEX \<address\>,\"\<hexadecimal\>\"

For example, LOAD \*HEX 30000,\"0A014020\" loads the values 10 (0Ah), 1, 64 (40h) and 32 (20h) starting at address 30000.

## 12.3 Machine Code Execution

**Execute a machine code routine (LOAD USR):**

> LOAD USR \<address\>

Equivalent to RAND USR but with three important advantages:

- Does not modify the random number generator.

- The routine is called from the top level of BASIC, leaving the alternate registers BC\', DE\' and HL\' available and the stacks clean.

- The rest of the line is not parsed syntactically, allowing the routine to perform its own parameter parsing via RST 18h and RST 20h.

Upon entry to the routine, the BC register contains the address called.

| **ℹ** | *Limitation with numeric literals: if the routine uses the ROM\'s SCANNING routine to parse parameters, expressions with direct numeric literals (e.g. USR 40000) will not work correctly. Use VAL \"number\" or CODE \"character\" as a workaround.* |
|------|------------------------------------------------------------------|

## 12.4 Input/Output Port Access

**Write to a port (\*OUT):**

> LOAD \*OUT \<port\>,\<value\>

**Read from a port (\*IN):**

> LOAD \*IN \<port\> TO \<variable\>

| **ℹ** | *TO is the BASIC token (SHIFT + 4), not typed letter by letter.* |
|-------|------------------------------------------------------------------|

## 12.5 16-bit Memory Access

**Read a 16-bit memory value (LOAD PEEK):**

> LOAD PEEK \<address\> TO \<variable\>

Reads two consecutive bytes from memory starting at \<address\> and stores them as a 16-bit value in \<variable\>.

**Writing a 16-bit value to memory (LOAD THEN POKE):**

> LOAD THEN POKE \<address\>,\<value16\>

**Set the upper memory limit for BASIC (LOAD THEN CLEAR):**

> LOAD THEN CLEAR \<address\>

Sets the last RAM address available for BASIC (RAMTOP ends up at that address plus one: LOAD THEN CLEAR 32767 restores the standard value for a 16K ZX81, RAMTOP = 32768). Unlike the standard CLEAR command, this does not clear variables; it only clears the GOSUB stack. Use a separate CLEAR if you also want to clear variables.

## 12.6 Directory Access from a Program

These commands allow reading the content of an SD directory from within a BASIC program, useful for building file selection menus.

**Open a directory for reading (\*OPENDIR):**

> LOAD \*OPENDIR \<string\>

The string can include a full path and wildcards. If wildcards are used, the maximum number of retrievable entries is 512. This command leaves the directory ready to use with \*ROW.

**Read a directory entry (\*ROW):**

> LOAD \*ROW \<number\> TO \<variable\$\>

Reads the directory entry with the given number (starting from 1) and stores it in the string variable. If the number is out of range, returns an empty string.

**Example --- file selection menu in BASIC:**

> 10 LOAD \*OPENDIR \"JUEGOS/\*.P\"
>
> 20 FOR I=1 TO 10
>
> 30 LOAD \*ROW I TO A\$
>
> 40 IF A\$=\"\" THEN GOTO 70
>
> 50 PRINT I;\". \";A\$
>
> 60 NEXT I
>
> 70 INPUT \"Select: \";N
>
> 80 LOAD \*ROW N TO A\$
>
> 90 LOAD FAST A\$

# 13. Program Examples

This section contains example programs that illustrate the use of the SD81 Booster\'s main features. All are written in standard ZX81 BASIC with the interface extensions.

| **ℹ** | *Texts in brackets (e.g. \[SINCLAIR\]) are entered in inverse video on the ZX81 by pressing SHIFT + 9 before each character. CHR\$ 8 corresponds to the ZX81 grid graphic character (code 8).* |
|------|------------------------------------------------------------------|

## 13.1 Real Time Clock (RTC)

Demonstrates three clock adjustment formats: full date and time, date only and time only.

> 10 LET A\$=\"2025-11-10 13:48:00.00\"
>
> 15 LOAD \*RTC
>
> 16 PRINT
>
> 20 LOAD \*RTC=A\$
>
> 25 LOAD \*RTC
>
> 26 PRINT
>
> 30 LOAD \*RTC=\"2026-11-10\"
>
> 35 LOAD \*RTC
>
> 36 PRINT
>
> 40 LOAD \*RTC=\"12:20\"
>
> 45 LOAD \*RTC
>
> 46 PRINT
>
> 50 LOAD \*RTC=\"13:20:35\"
>
> 55 LOAD \*RTC
>
> 56 PRINT

Displays the current time (line 15), then adjusts it via a string variable (line 20), then changes only the date (line 30), then only the time in short format (line 40) and finally with hours, minutes and seconds (line 50). After each adjustment it prints the result to verify it.

## 13.2 RTC Battery Status (BAT)

> 10 LOAD \*BAT TO A\$
>
> 20 PRINT A\$

Reads the real time clock battery status and displays it on screen. If the battery is low, the displayed value will indicate it.

## 13.3 MC45 Mode Check

Checks whether machine code mode in blocks 4 and 5 is active by loading a small assembly routine and executing it:

> 10 LOAD \*HEX 40000,\"010203C9\"
>
> 20 IF USR 40000=770 THEN GOTO 100
>
> 30 PRINT \"MC45 INACTIVE\"
>
> 40 STOP
>
> 100 PRINT \"MC45 ACTIVE\"

Loads a Z80 routine at address 40000 (blocks 4-5) that returns the value of BC on exit (C9=RET). If MC45 is not active, the instructions in that area will not execute correctly and the value returned will not be 770. If MC45 is active, the routine executes correctly and jumps to line 100.

## 13.4 Superfast Mode --- Speed Demonstration

Visually compares the refresh speed in standard ZX81 SLOW mode versus the SD81 Booster Superfast mode:

> 4 SLOW
>
> 5 PRINT \"ZX81 SLOW MODE\"
>
> 6 PAUSE 250
>
> 7 POKE 2045,85
>
> 8 POKE 16418,0
>
> 9 CLS
>
> 10 GOSUB 1000
>
> 15 CLS
>
> 20 POKE 2045,170
>
> 30 PRINT \"SD81-BOOSTER SUPER FAST MODE\"
>
> 31 PAUSE 250
>
> 35 CLS
>
> 36 FAST
>
> 37 GOSUB 1000
>
> 40 GOTO 40
>
> 1000 PRINT \"\[CHR\$ 0\]123456789ABCDEFGHIJKLMNOPQRSTUV\";
>
> 1010 FOR N=1 TO 22
>
> 1020 PRINT \"0123456789ABCDEFGHIJKLMNOPQRSTUV\";
>
> 1030 NEXT N
>
> 1040 PRINT \"0123456789ABCDEFGHIJKLMNOQRSTUV\[CHR\$ 0\]\";
>
> 1050 RETURN

| **ℹ** | *\[CHR\$ 0\] in lines 1000 and 1040 represents character 0 in inverse video as seen in the original listing.* |
|------|------------------------------------------------------------------|

The program first shows a full screen of text in standard ZX81 SLOW mode, where the CPU dedicates time to video refresh. Then it activates Superfast mode (POKE 2045,170) and repeats the same screen fill with FAST, showing the speed difference.

## 13.5 Spectrum Image Loading

Loads a Spectrum format image (.SCR) from the /SD81/SCR/ folder on the SD and displays it using the interface\'s HiRes Spectrum mode:

> 5 LOAD \*CD \"/SD81/SCR\"
>
> 15 LET HFILE=32768
>
> 20 POKE 2044,HFILE/256
>
> 25 POKE 2045,172
>
> 30 LOAD \*OUT 32751,39
>
> 40 LOAD \*OUT 251,6
>
> 50 LOAD FAST \"GHOST-KART-2.SCR\" CODE HFILE
>
> 190 IF INKEY\$=\"\" THEN GOTO 15
>
> 200 POKE 2045,85
>
> 210 LOAD \*OUT 32751,0

**Line by line explanation:**

- Line 5: changes to the /SD81/SCR directory on the SD.

- Line 15: defines HFILE=32768 (8000h), start of block 4.

- Line 20: writes the high byte of the screen file address to the interface register.

- Line 25: activates Superfast HiRes Spectrum mode (POKE 2045,172).

- Lines 30-40: configures border colour registers via the interface output port.

- Line 50: loads the file GHOST-KART-2.SCR at address HFILE (32768).

- Line 190: while no key is pressed, it goes back to line 15 and reloads the image; when one is pressed, it carries on to line 200.

- Line 200: deactivates Superfast mode.

- Line 210: restores the output register to 0.

## 13.6 Wide Screen Modes --- COL80 / COL70 / COL32 Commands

The SD81 Booster lets you widen the text screen in Superfast mode, from the ZX81's standard 32 columns to 70 or 80. Unlike a direct POKE 2045, these commands also adapt the ROM's own routines (PRINT, PRINT AT, CLS, SCROLL, the listing editor) to the new width, so standard BASIC works exactly as before, just with more columns per line.

**Activate 80 columns (7-pixel characters):**

> LOAD \*COL80

**Activate 70 columns (8-pixel characters):**

> LOAD \*COL70

**Return to 32 columns, native video:**

> LOAD \*COL32

The 70- and 80-column modes occupy exactly the same physical screen width (80 characters at 7 pixels equal 70 at 8), so switching between them does not move or resize the picture: only the number of text columns that fit changes. All three commands switch to FAST mode automatically (in Superfast mode the interface generates the video, not the CPU, so SLOW gains nothing); COL32 does the opposite and returns to SLOW.

Switching modes clears the screen (equivalent to CLS): the previous mode's screen content is not preserved, because the width of each row in the screen area changes.

**TAB and PLOT:**

TAB and PLOT work in all three modes, like the rest of the printing commands (PRINT, PRINT AT, CLS, SCROLL). In 70 and 80 columns, a TAB beyond the line width gives error B instead of wrapping round as in 32 columns. PLOT and UNPLOT accept X from 0 to 139 in 70 columns and from 0 to 159 in 80.

## 13.7 ESTELA: a 256-colour shoot-\'em-up

ESTELA is a vertical shoot-\'em-up made to show what the 160x100 256-colour mode (Appendix F) can do. There are five levels with tile backgrounds, and the background scrolls down with the FPGA\'s ring scroll. The ships are format B sprites and the music is VGM. The sound effects go through the interface\'s AY chips.

![](media/image10.png){width="3.0in" height="2.25in"} ![](media/image11.png){width="3.0in" height="2.25in"}

*ESTELA: the title and a game in the first level*

### Installation and loading

ESTELA is in Software.zip, in the folder SD81/GAMES/ESTELA. Copy the whole folder to the SD and load ESTELA.B81. This loader reads ESTELA.BIN and the rest of the files in the same folder, so they all have to be together:

| **File** | **What it is** |
|-----------------------------|-------------------------------------------|
| **ESTELA.B81, ESTELA.BIN** | The BASIC loader and the game |
| **HOJA.BIN** | The ship graphics (sprites) |
| **NIVEL1.I16 \... NIVEL5.I16** | The background of each level (.I16 image with the tiles and their palette) |
| **NIVEL1.MAP \... NIVEL5.MAP** | The map and the waves of each level |
| **TITULO.I16** | The title screen (optional: without it, the game starts straight away) |
| **NIVEL1.VGM \... NIVEL5.VGM, TITULO.VGM, JEFE.VGM, FINAL.VGM, GAMEOVER.VGM** | The music (all optional) |
| **ESTELA.REC** | The high score; the game itself creates it the first time you beat it |

You need FPGA 1.7 or later (the one of firmware version 1.8). The EightyOne emulator does not yet have the ring scroll of the 160-pixel modes, so there the background does not move properly: the game is meant for the real hardware.

### The title

If TITULO.I16 is present, the game starts at the title, with the high score below and the music TITULO.VGM. SPACE starts the game, X returns to BASIC and M turns the music off or on.

### Keys

| **Key** | **Action** |
|-----------------|-------------------------------------------------------|
| **O P Q A** | Move the ship (left, right, up, down) |
| **SPACE** | Fire; if you hold it down, it fires by itself |
| **B** | Drop a bomb (if you carry any) |
| **M** | Music on / off (it also works at the title; it lasts until you leave the game) |
| **R** | Restart the current level, with 3 lives and the score at 0 |
| **S** | Scroll speed: the level\'s, half, double, stopped and then the level\'s again. The border colour shows which one is set: green, cyan, yellow or red |
| **I** | Infinite lives on / off, for practice (the border turns bright) |
| **X** | Exit to BASIC |

With the DB9 joystick there is nothing to set up: the factory assignment (LOAD \*JOY \"QAOP \", see 9.6) already moves the ship and fires.

### How to play

- **Lives and score.** You start with 3 lives. Each enemy shot down gives 10 to 60 points, depending on the type. So that it does not cover the scenery, the score only appears at the top for a moment: when you lose a life, when you pick up a power-up and at the end of the level. At that moment the lives and bombs you have left also appear. After losing a life, the ship blinks for a while and cannot be shot down.

- **Power-ups.** Now and then a power-up comes down; fly over it to pick it up. The weapon gives double fire until you lose a life. The shield stops you from being shot down for about 5 seconds. The bomb is kept to use with B (you can carry up to two): when you drop it, the screen shakes, all the enemies in view explode (and give their points) and the boss loses 10 hits of life. A bomb never finishes off the boss on its own.

- **The boss.** At the end of each level the WARNING message blinks and the boss comes in, with the music JEFE.VGM. The boss goes from side to side and fires bursts. In the first level it takes 40 hits, and each level takes more. When you bring it down you score 1,000 points and WELL DONE appears.

- **Levels.** When each level begins its number appears for a couple of seconds and, after the boss, the next one is loaded (while it loads, the screen stays still for a moment). You keep the score and the lives, but the weapon and the bombs are lost. When you beat the boss of level 5, FINAL.VGM plays with a long WELL DONE, of almost a minute. Then the game goes back to level 1 with one more round of difficulty: the enemies fire more often and the boss takes more hits and fires faster. There are two extra rounds at most.

- **End of the game.** With no lives left, GAME OVER appears and GAMEOVER.VGM plays. After about 2 seconds, SPACE starts another game from level 1, with the initial difficulty.

- **High score.** If at the end of the game you have beaten the high score, the game stores it in ESTELA.REC, in the game\'s folder. To reset it, delete that file.

### The music

All of it is optional. If the music of a level is missing, that of level 1 plays. If the boss or the ending music is missing, the level\'s music goes on. If the title or game over music is missing, nothing plays. You can use your own music by copying VGM files of the AY chip (Appendix G) with those names.

### If it does not start

If a file is missing or wrong, the game returns to BASIC and prints ERROR DE CARGA n:

| **n** | **What happens**                  |
|-------|-----------------------------------|
| **1** | NIVEL1.I16 is missing             |
| **2** | NIVEL1.I16 is not an .I16 image   |
| **3** | NIVEL1.MAP is missing             |
| **4** | NIVEL1.MAP is not an ESTELA level |
| **5** | The level takes more than 6 KB    |
| **6** | The level is malformed            |
| **7** | HOJA.BIN is missing               |

If in the middle of a game the loading of a level after level 1 fails (because it is missing or wrong), the game does not stop: it goes back to level 1 with one more round of difficulty. It only returns to BASIC with the error if it cannot load level 1 either.

### For programmers

The sources are in EXAMPLES/ESTELA: estela.asm is the game, assembled with pasmo (compila.bat), and the tools/ folder has the PC tools, in Python, that generate the levels, the sprite sheet and the title from PNG and text files (make.py generates everything; tools/README.md explains the formats, and map2bin.py \--check checks that a level does not put more enemies on a line than the sprite engine can draw).

It is a good example of the 256-colour mode, for several reasons: the palette with colour cycling (water, lava, lights), the ring scroll written on every VSYNC, the 64 format B sprites with the sheet in block 3 and the 16-colour palette, the level map in an SRAM page mapped into block 1, and the SD files read and written with the MCU commands (15.5).

## 13.8 SOLITARIO: Klondike with a mouse

SOLITARIO is the Klondike solitaire (draw 1 or 3 cards), in the native HiRes mode of Superfast (POKE 2045,171) with Chroma81 in mode 0, which gives one colour attribute per line byte: that way red and black cards can overlap at any height with no colour clash. It is played entirely with the Bluetooth mouse (9.10), dragging the cards with sprites; the keyboard only has N, D and Q as a backup. It needs the WiFi module for the mouse and a ROM without LOAD \*ROMLOCK (it uses the sprites, POKE 2100-2131).

![](media/image12.png){width="3.6in" height="2.7in"}

*SOLITARIO after drawing twice from the stock*

**Installation.** It is in the folder SD81/GAMES/SOLITARIO: copy SOLITARIO.B81 and SOLITARIO.BIN, together, to the SD and load SOLITARIO.B81.

**How to play:**

- **Dragging.** Hold down the left button on a face-up card of the tableau (it takes along the ones on top of it), on the top card of the waste pile or on one in a foundation, and release it where you want it. If the move is legal, it stays there; if not, the card slides back to its place. A click without moving (less than 3 pixels) does not count as a drag.

- **Double click or right click** on the top card of a column or of the waste pile: it sends it straight to the foundation if it fits.

- **Click on the stock:** it draws 1 or 3 cards, depending on the mode, to the waste pile. With the stock empty, a click recycles the whole waste pile, with no limit on the number of passes.

- **Face-down cards** turn over by themselves when nothing is left on top of them.

- **The rules** are the usual ones: on the tableau you build down one at a time alternating colours (an empty column only takes a King), and on the foundations you build up from the Ace to the King in the same suit (you can move a card from a foundation back to the tableau).

- **Auto-complete.** As soon as the stock and the waste pile are empty and the whole tableau is face up, the game sends the cards to the foundations by itself, one after another.

- **Victory.** When the tableau is empty, the cards jump from the foundations, fall with gravity and bounce leaving a trail of colour. A click or any key deals a new game, without waiting for the animation to end.

**Status bar.** At the bottom appear the score, the time (mm:ss) and three buttons with a click area: NEW (new game), D3 or D1 (switches the draw from 1 to 3 cards or back, and deals) and QUIT (exits to BASIC). The same actions are on the keyboard: N, D and Q.

**Score and time** (as in Windows):

| **Move**                                  | **Points**                    |
|-------------------------------------------|-----------------------------|
| **Waste pile to tableau**                 | +5                            |
| **Waste pile or tableau to a foundation** | +10                           |
| **Turning a card over**                   | +5                            |
| **From a foundation to the tableau**      | -15                           |
| **Recycling the waste pile**              | -100 (draw 1) or -20 (draw 3) |
| **Every 10 seconds**                      | -2                            |

The score never goes below 0 or above 9999. The clock starts with the first move or the first click on the stock. There is no undo.

## 13.9 SCUMM: Maniac Mansion, Zak McKracken, Indiana Jones and Monkey Island

The SD81 Booster can run LucasArts graphic adventures with a SCUMM interpreter written for the Z80: Maniac Mansion and Zak McKracken (SCUMM v2), Indiana Jones and the Last Crusade (v3) and Monkey Island (v4). The game data belongs to its owners and is not distributed: it is converted on the PC, from the original files of each game, with the tools in the project\'s SCUMM folder (each engine version has its own folder with its interpreter and its converter). They need an FPGA with extra sprites (version 1.8 or later), with the scroll row mask (POKE 2091-2093), and a ROM without LOAD \*ROMLOCK. The Bluetooth mouse (9.10) is optional: without it you play with the keyboard.

![](media/image13.png){width="3.0in" height="2.25in"} ![](media/image14.png){width="3.0in" height="2.25in"}

*Maniac Mansion (choosing the kids) and Zak McKracken*

**How to start it.** Change to the game\'s folder (LOAD \*CD, 8.2) and type on a single line (here, for Zak; the others are MANIAC.B81, INDY3.B81 and MONKEY.B81):

LOAD FAST \"ZAK.B81\" THEN GOTO 1

You can also open the .B81 directly from the file explorer (Appendix J). Do not load it with one command to start it later with RUN or GOTO 1: it gives error 4/10, because the loader needs the BASIC screen (D-file) to be still collapsed and by then it has been expanded. In Maniac Mansion, Zak and Indiana Jones, the SCUMM.BIN interpreter goes in the folder above (SCUMM/V2 for the first two, SCUMM/V3 for Indiana Jones); in Monkey Island, in the game\'s folder.

**Keyboard (Maniac Mansion and Zak McKracken):**

| **Key** | **Action** |
|---------------------|--------------------------------------------------|
| **Q A O P** | Move the cursor |
| **SPACE or M** | Click |
| **Digits** | Those of the phrases and verbs that use them; 9 is ESC |
| **X** | Exit |
| **T** | Text up / down (see below) |
| **B or . (full stop)** | Skip the message on screen; B also acts as ESC (or right click) if there is a cutscene that can be skipped |
| **U and J** | Scroll the inventory up and down, two at a time |
| **I, K and L** | Pick up the object in the 1st, 3rd and 4th inventory slot (the 2nd has no key) |
| **SHIFT+J and SHIFT+K** | Lower and raise the text speed, from 0 to 9 (6 by default; it is lost on reset) |

**Text up or down.** By default the messages (for example, Zak\'s television one) appear at the bottom and cover the inventory while they are on screen. With T they move to a fixed band of 4 rows at the top, and the inventory and the sentence stay free to use an object while you read. While it lasts, the picture loses its top 4 rows (they are cropped, not shifted) and a click in that band counts as a click on the scene. Pressing T again returns the text to the bottom. The choice is not stored in saved games or across a reset.

**With the mouse.** If LOAD \*MOUSE says CONNECTED, the mouse moves the cursor, the left button is the click (verbs, sentence, inventory and scene) and the right one, on the scene, cancels the sentence and walks. The keyboard keeps working at the same time.

**Maniac Mansion and Zak: colour.** At start-up, SCUMM loads the 16-colour palette (Appendix F) with the usual Chroma81 colours, except number 6, which changes from yellow to brown (the EGA one), so that brown backgrounds do not come out olive green. It needs the FPGA with the 16-colour palette; without it, brown comes out yellow and there is no other change.

**Characters and exiting.** The characters are drawn at their original size. With three large characters on screen, the one that does not fit whole may not be drawn (the limit is 78 sprites and 12 per line). The extra sprites use ZX81 system memory, so when you exit SCUMM after using them the computer restarts instead of returning to BASIC.

**Saved games.** They are saved in the game\'s folder, as SAVE01.SAV, SAVE02.SAV\... Updating the program, or reconverting the graphics, the palette, the costumes or the sounds, does not invalidate them; they only expire (loading gives an error and you have to start again) when the game or the format of what is saved changes.

**Indiana Jones and the Last Crusade (v3).** The EGA version, complete. The mouse moves the cursor, the left button is the click and the right one is ESC (skip the cutscene). The keyboard keeps working at the same time:

| **Key** | **Action** |
|---------------------|--------------------------------------------------|
| **SHIFT+5, 6, 7 and 8** | Move the cursor: left, down, up and right |
| **ENTER** | Click |
| **Letters** | The verb that has that key in the original game (X is Look) |
| **Digits** | The numeric keypad of the PC, used in the fights |
| **SPACE** | Pause |
| **SHIFT+SPACE** | ESC (skip the cutscene) |
| **SHIFT+S** | Save and load (the F5 of the game); SHIFT+0 deletes while typing the name |
| **SHIFT+R** | Restart the game |
| **SHIFT+X** | Exit |

Games are saved in the game\'s folder (SAVE01.SAV, SAVE02.SAV\...). The IQ score accumulated across games is not kept. The code-wheel copy protection is skipped automatically.

![](media/image24.png){width="4.0in" height="3.0in"}

*Indiana Jones and the Last Crusade: the college gym*

**Monkey Island (v4).** The mouse is the main controller: pressing both buttons at once skips the scene (ESC, as in ScummVM) and the right one is just the game\'s normal right click. The interface (verbs, sentence and inventory) uses the game\'s proportional font and follows the 256-pixel moving window. SHIFT+S opens the save and load menu (the F5 of ScummVM; it does nothing in the scenes where the game disables it, such as some in the introduction): the game stops and a box appears with Save, Load and Play (Q and A, or SHIFT+7 and SHIFT+6, to move; ENTER; S, L and P directly; SHIFT+SPACE or the right button to go back). Save and Load show 31 slots in pages of 8 (SHIFT+5 and SHIFT+8 change page) with the name of each game. In Save you type the name of the highlighted slot (letters, digits, space and full stop; SHIFT+0 deletes; up to 24 characters) and ENTER, or the OK button, saves; in Load you choose and ENTER, or OK, loads. With the mouse you click the rows and the Prev, Next, OK and Cancel buttons. The files are SAVE01.SAV to SAVE31.SAV, in the game\'s folder; you cannot save in room 0. The menu texts are in English, like the game\'s.

![](media/image15.png){width="3.0in" height="2.25in"} ![](media/image16.png){width="3.0in" height="2.25in"}

*Monkey Island: a dialogue and the load menu*

## 13.10 AGI: the Sierra adventures

The SD81 Booster also runs the Sierra adventures made with AGI version 2, with an interpreter written for the Z80 that draws them in the 160x200 16-colour mode (Appendix F), so it needs an FPGA that has that mode. These games have been tested:

| **Game**                                    | **Folder** |
|---------------------------------------------|------------|
| **Space Quest I**                           | SQ1        |
| **Space Quest II**                          | SQ2        |
| **King\'s Quest I**                         | KQ1        |
| **King\'s Quest II**                        | KQ2        |
| **Police Quest I**                          | PQ1        |
| **Leisure Suit Larry I**                    | LARRY1     |
| **The Black Cauldron (PC 2.00, AGI 2.439)** | BC         |

AGI version 3 games are not supported yet (for example, The Black Cauldron 2.10 from 1988).

![](media/image25.png){width="4.0in" height="3.0in"}

*King\'s Quest I: in front of the castle*

**How to prepare a game.** The games are not distributed: they are converted on the PC from your own original copy (files LOGDIR, PICDIR, VIEWDIR, SNDDIR, VOL.0, VOL.1\..., WORDS.TOK and OBJECT) with the SD81 Booster converters package, which needs Python 3.8 or later. Put the files in a folder with the name in the table, because the converter applies settings specific to each title, and run from the package folder:

python convert.py agi C:\\games\\SQ2

Copy the AGI folder that appears in OUT to the root of the SD card.

**How to start it.** Change to the game\'s folder and load the program (or open it from the file explorer):

LOAD \*CD \"/AGI/V2G4/SQ2\"

LOAD FAST \"AGIVM.B81\" THEN GOTO 1

**Keyboard (the mouse is not used):**

| **Key** | **Action** |
|---------------------|--------------------------------------------------|
| **5, 6, 7 and 8** | Move the character: left, down, up and right (they combine into diagonals) |
| **Letters, space and full stop** | Type the commands; ENTER sends them |
| **9** | Menus (ESC) |
| **0** | Delete the last character |
| **1** | Clear the typed line |
| **4** | Repeat the last command |
| **2 and 3** | Save and restore a game |
| **ENTER+6, 7, 8 or 9** | F4, F6, F8 and F10, used by some games |
| **SHIFT+key** | Capitals and digits |
| **ENTER+key** | Symbols |

The help screen of each game (menu, Help) explains its keys and includes the symbol table. Games are saved in the SAV subfolder of the game.

# 14. Error Codes

When an error occurs, the ZX81 displays a code at the bottom of the screen followed by the line number where it occurred. The error codes related to the SD81 Booster are:

| **Code** | **Meaning** |
|--------|----------------------------------------------------------------|
| **A** | Invalid argument (incorrect filename, parameter out of range, or hexadecimal string with incorrect length in \*PEG or \*HEX). |
| **D** | The user pressed BREAK to interrupt an operation (e.g. during a directory listing). |
| **G** | File or folder not found on the SD card. |
| **H** | The path is not a folder (for example, LOAD \*CD on a file). |
| **I** | The operation could not be done: it could not create, delete or rename (for example, \*RD on a folder that is not empty). |
| **J** | A file or folder with that name already exists (when creating a folder, or moving or renaming). |
| **K** | File too large. |
| **L** | The destination file could not be created when copying. |
| **M** | Write error (for example, with the card full). |
| **N** | The file could only be read in part. |
| **P** | Could not load: a .B81 file with errors (details with LOAD THEN PRINT \"\*B81ERR\"), or a .Z81 snapshot without the debugger (/SYS/DEBUG.BIN is missing), with the debugger stopped, or with a snapshot in progress. |
| **Q** | The file is not a valid VGM. |
| **R** | No VGM is open (STOP, PAUSE or CONT without a file loaded). |
| **S** | Operation not allowed inside a .T81 file. |
| **T** | Invalid LOAD \*JOY string. |

| **💡** | *If the card keeps giving errors, remove it, check that it is formatted as FAT32 and insert it again. If the error persists, try another card.* |
|------|------------------------------------------------------------------|

# 15. For Programmers

This section is aimed at developers who wish to take advantage of the SD81 Booster\'s advanced capabilities from Z80 machine code, including the expansion ROM routines and the MCU communication system.

## 15.1 Expansion ROM Map

The expansion ROM occupies block 1, starting at address 8192 (2000h):

| **Address** | **Content / Routine** |
|---------|---------------------------------------------------------------|
| 2000h | String \'SD81\' in ZX81 character encoding |
| 2004h | ROM version byte (high nibble = major, low nibble = minor). PEEK 8196. |
| 2005h | Routine: returns in HL the return address of the caller |
| 2006h | Routine: Runs JP (HL) --- emulates CALL (HL) |
| 2007h | GetMCUVersion --- MCU version in BC (B=0, C=version). USR 8199. |
| 200Ah | WaitClkDiff --- wait for a different clock bit than C bit 7 |
| 200Dh | WaitClkEq --- wait clock bit equal to C bit 7 |
| 2010h | OutWaitDiff --- sends A to the data port and waits for different clock |
| 2013h | OutWaitEq --- sends A to the data port and waits for equal clock |
| 2016h | WaitDiffBrk --- like WaitClkDiff but allows BREAK (does not return if pressed) |
| 2019h | WaitEqBrk --- like WaitDiffBrk but expect equality |
| 201Ch | SendString --- sends string to MCU prefixed by length. B=length, DE=address |
| 201Fh | SendStrLoop --- sends B bytes to MCU from DE without waiting for clock changes |
| 2022h | ReportStatus --- reads a byte from the MCU; if ≠0, raises BASIC error (1=G, 2=H, \...) |
| 2025h | PrintBPaged --- prints character with paging. B=character (0--63 or 128--191) |
| 2028h | Cmd64C --- Activate 64 character mode (= LOAD \*64C) |
| 202Bh | Cmd128C --- Activate 128 character mode (= LOAD \*128C) |
| 202Eh | GetPhase --- clock status in C bit 7 bit |
| 2031h | GetData --- reads the MCU\'s data port. Result in A. Does not modify flags. |
| 2034h | SD81_RESET --- RESET entry point. Requires NMI and DI disabled; HL=continuation address. |
| 2037h | SD81LOADCMD --- entry point for the extended LOAD command |
| 203Ah | SD81SAVECMD --- entry point for extended SAVE command |
| 203Dh | SD81RUNCMD --- entry point for extended RUN command |

**Get version from BASIC:**

> 10 LET V=USR 8199
>
> 20 LET MAJ=INT(V/16)
>
> 30 LET MIN=V-16\*MAJ
>
> 40 PRINT \"VERSION MCU: \";CHR\$(MAJ+28);\".\";CHR\$(MIN+28)

## 15.2 I/O Ports and MCU Protocol

| **Port** | **Function** |
|-------|-----------------------------------------------------------------|
| **E7h** | Memory Mapper |
| **A7h** | MCU data port (read and write). |
| **AFh** | MCU control port (write=reset MCU; bit 7 on read=clock bit, bits 6..1 are the VSYNC counter since the last read and bit 0 on read indicates the instantaneous state of VSYNC) |

### VSYNC Synchronisation

Bit 0 of port AFh reflects the status of the vertical sync interrupt (VSYNC). This allows the CPU to wait for the start of screen refresh precisely, without needing interrupts or the HALT command.

Bits 6..1 are the VSYNC counter since the last read and bit 0 on read indicates the instantaneous state of VSYNC)

On the ZX Spectrum, many games used HALT or an IM1/IM2 interrupt routine to synchronise with the vertical scan. On the SD81 Booster this mechanism replaces that functionality and is especially useful when porting Spectrum games.

**Example VSYNC wait loop in Z80 assembly:**

> WAIT_VSYNC:
>
> in a,(0AFh) ; Read MCU Data Port
>
> and 01h ; isolate bit 0 (VSYNC)
>
> jr nz,WAIT_VSYNC ; wait until VSYNC = 0
>
> WAIT_VSYNC2:
>
> in a,(0AFh)
>
> and 01h
>
> jr z,WAIT_VSYNC2 ; wait edge (VSYNC = 1)
>
> ; Synchronized with the start of the frame

| **⚠** | *Writing any value to port AFh causes a software reset of the MCU. This should not be done while the MCU is saving or copying a file.* |
|------|------------------------------------------------------------------|

The communication is synchronised via the clock bit (bit 7 of port AFh), which is toggled with each read or write on A7h. The Z80 must wait for the bit to change before the next operation.

**Example --- GETBYTE command (index 16 of MCU internal memory):**

> in a,(0AFh) ; Read Start Clock Bit
>
> ld c,a
>
> ld a,20h ; GETBYTE code
>
> out (0A7h),a ; Send command
>
> WAIT1: in a,(0AFh)
>
> xor c
>
> jp p,WAIT1 ; Wait for a different clock
>
> ld a,16 ; index
>
> out (0A7h),a ; send parameter
>
> WAIT2: in a,(0AFh)
>
> xor c
>
> jp m,WAIT2 ; wait for equal clock
>
> in a,(0A7h) ; read response --- result in A

## 15.3 Memory Mapper (port E7h)

In simple paging mode (up to 256 KB), the 8 bits written to port E7h are interpreted as follows:

| **Bits**               | **Function**        |
|------------------------|---------------------|
| **D2, D1, D0**         | Block number (0--7) |
| **D7, D6, D5, D4, D3** | Page number (0--31) |

To access all 64 pages of full mode (512 KB), use the OUT (C),r instruction with the page number in B and the block number in another register. If A contains the block number (0--7) and B the page (0--63):

> ld c,0E7h ; mapper port
>
> out (c),a ; select page B in block A

The change between simple and full mode is done via an MCU command (FULLPAGING and HALFPAGING commands, see section 15.5).

On top of the mapper, the FPGA can add to the page a different offset depending on the type of Z80 access (code, read, write or stack): these are the segments CS, DS, ES and SS, described in Appendix O.

## 15.4 Debug Console (USB-C Port)

The USB-C port on the interface also works as a serial debug port. When connected to a computer, the operating system detects a virtual serial port associated with the CH340G chip. On some systems the CH340 drivers may need to be installed.

**Connection parameters:**

| **Parameter**    | **Value**   |
|------------------|-------------|
| **Speed**        | 115200 baud |
| **Data bits**    | 8           |
| **Parity**       | None        |
| **Stop bits**    | 1           |
| **Flow control** | None        |

With any serial terminal program (PuTTY on Windows, minicom on Linux, CoolTerm on macOS, or the Arduino IDE\'s own Serial Monitor) it is possible to monitor in real time the MCU messages, including: boot progress, SD access errors, firmware update progress, and debug messages from the filesystem, VGM, PEG and speech synthesis.

The console also accepts the hardware debugger\'s commands (see Appendix L); h shows their help.

| **ℹ** | *The production firmware emits basic status messages via the serial port. Recompiling the firmware with the DEBUG macro active produces much more detailed output, useful for advanced diagnostics and development.* |
|------|------------------------------------------------------------------|

## 15.5 Complete MCU Command Table

Commands are sent to the MCU by writing their code to data port A7h, following the clock bit synchronisation protocol described in section 15.2. All string parameters are preceded by a byte with the length.

### Error codes returned by commands

| **Code** | **Meaning**                                      |
|----------|--------------------------------------------------|
| **0**    | Success                                          |
| **1**    | File or directory not found                      |
| **2**    | Not a directory                                  |
| **3**    | Operation error (could not create/delete/rename) |
| **4**    | File or directory already exists                 |
| **5**    | File too large                                   |
| **6**    | Could not create destination file                |
| **7**    | Write error                                      |
| **8**    | Partial read error                               |
| **10**   | Error in a .B81 file or in a .Z81 snapshot       |
| **11**   | The file is not a valid VGM                      |
| **12**   | No VGM file open                                 |
| **13**   | Operation not permitted in T81 directory         |
| **14**   | Invalid joystick parameter                       |

### System commands

| **Code** | **Name** | **Parameters** | **Response** | **Description** |
|------|----------------|------------|---------|------------------------------|
| **0** | **NOP** | **---** | **---** | **No operation. Only synchronises the clock.** |
| 1 | VERSION | --- | 1 byte: version | Returns the MCU version. Same format as byte at 2004h. |
| 13 | GET_NEXT_CHAR | \-\-- | EOT + Status | The Z80 sends it to ask for the next character of a text reply (TYPE, DIR, FREE_TXT). As a stand-alone command, it returns EOT and status 0. |
| 31 | GET_FPGA_VERSION | \-\-- | 1 byte: version | Returns the FPGA version (read from flash at start-up). |
| 32 | GETBYTE | 1 byte: index (0--255) | 1 byte: value | Reads a byte from MCU internal memory. Indices 0--127: volatile system variables. Indices 128--255: EEPROM (persistent). |
| 33 | SETBYTE | 1 byte: index + 1 byte: value | --- | Writes a byte to internal memory. |

### Filesystem commands

| **Code** | **Name** | **Parameters** | **Response** | **Description** |
|------|-------------|----------------|-----------------------|---------------|
| **2** | **PWD** | **---** | **String + EOT + status** | **Returns the current directory in ZX81 encoding.** |
| 3 | CD | String: path | Status | Changes the current directory. Accepts absolute (/) and relative paths. |
| 4 | DEL | String: filename | Status | Deletes a file from the current directory. No wildcards. |
| 5 | MKDIR | String: filename | Status | Creates a subdirectory. |
| 6 | RMDIR | String: filename | Status | Removes an empty directory. |
| 7 | MOVE | String: source + String: destination | Status | Renames or moves a file. |
| 8 | COPY | String: source + String: destination | Status | Copies a file. Date/time is not preserved. |
| 9 | LOAD | String: filename | 2B length + N bytes + Status | Loads a file. .P/.81: calculates real size. .ROM: loads at address 0 and resets. .WAV: plays audio. |
| 10 | SAVE | String: filename + 2B length + N bytes | Status | Saves a data block as a file on the SD. |
| 11 | TYPE | String: filename | String char by char + EOT + Status | Sends the content of a text file. With \* searches in /MAN/ with .TXT extension. |
| 12 | DIR | String: path/wildcard | String char by char + EOT + Status | Lists the directory, including file sizes. |
| 14 | FREE_TXT | --- | String + EOT + Status | Returns SD total and free space as text. |
| 15 | FREE | --- | 4B total + 4B free + Status | Space total and free in KB as 32-bit little-endian values. |
| 16 | OPENDIR | String: path/wildcard | Status | Opens a directory and builds an internal array (max. 512 entries). |
| 17 | GETROWLEN | 2B: index | 1B: length + Status | Length of the name of entry index in the array opened with OPENDIR. |
| 18 | GETROW | 2B: index | 1B: length + N bytes + Status | Name of entry index in ZX81 encoding. Index 0 = current directory. Directories between \< and \>. |
| 53 | F_OPEN | Handle(0..3)+name in ASCII | 1B: status | Open a big file (32 bits size) in a specified file handle (0..3). Name is a ASCII Pascal string. |
| 58 | F_OPEN_ZX81 | Handle(0..3)+name in ZX81 | 1B: status | Open a big file (32 bits size) in a specified file handle (0..3). Name is a ZX81 Pascal string. |
| 54 | F_SEEK | Handle(0..3)+Offset (4 bytes Little endian) | 1B: status | Move read/write pointer to the specified position by offset |
| 55 | F_READ | Handle(0..3)+Count(2B Little Endian) | count bytes + 1B:status | Read count bytes. It Will send count bytes allways padding with zeroes if needed |
| 56 | F_WRITE | Handle(0..3)+Count(2B Little Endian)+info to write (count bytes) | 1B:status | Write count bytes. |
| 57 | F_CLOSE | Handle(0..3) | 1B:status | Close file |
| 59 | F_STAT | Handle(0..3) | 4B:size+2B:date+2B:time+1B:status | Returns the size (32 bits) and creation date/time (FAT format) of a file already opened with F_OPEN. |
| 71 | F_CREATE | Handle(0..3)+name in ASCII | 1B: status | Like F_OPEN, but it creates the file or empties it if it already existed. With F_WRITE it saves files of any size (SAVE stops at 64 KB). |
| 72 | F_CREATE_ZX81 | Handle(0..3)+name in ZX81 | 1B: status | Same as F_CREATE, with the name in ZX81 encoding. |
| 75 | LOAD_Z81 | String: name | Status (1B) + IM (1B) | LOAD \*Z81 (see 7.7), through the debugger monitor (Appendix L). The MCU reads the whole file before answering: Status 0 = the ROM fires the trap and the MCU loads everything when it stops; 1 no such file, 2 no \[MEMORY\], 3 malformed file, 10 not possible now (no /SYS/DEBUG.BIN, debugger stopped or snapshot in progress). IM is the snapshot\'s interrupt mode. Up to 1.6 command 70 was a loader of its own, without the monitor; it has been removed. |
| 76 | F_OPEN_IMG | Length + name in ASCII + 1B: placement (0 stretch, 1 keep proportions, 2 crop) | 1B: handle (0..3), \$FF does not exist, \$FE invalid BMP, \$FD out of memory, \$FC no free handle | Converts a .BMP or a JPG and offers it as a 160x100 256-colour .I16 (Appendix F), read and closed like an ordinary file. Only one at a time; it takes a few seconds. The reason for \$FE is left in /MAN/BMPERR.TXT. |
| 77 | MOUSE | 1B: op, plus the op\'s data (table in Appendix N) | Depends on the op (Appendix N) | Reads the Bluetooth mouse (op 0), centres it (1), sets its range and sensitivity (2), gives pairing orders to the module (3), reads its status (4) and its text (5). Equivalent to LOAD \*MOUSE and what the ROM uses. Appendix N. |
| 78 | BTDEV | 1B: op, plus the op\'s data (table in Appendix N) | Depends on the op (Appendix N) | Bluetooth keyboard and gamepad: reads the gamepad (op 0), assigns keys to its buttons (1 and 7, and 10 reads them), enables the gamepad pressing keys (2), gives pairing orders and reads status and text of the mouse, keyboard or gamepad (3 to 5), sets the keyboard mode (6) and layout (8) and reads the joystick keys (9). Equivalent to LOAD \*KEYB, LOAD \*PAD and LOAD \*JOY. Appendix N. |

### Hardware control commands

| **Code** | **Name** | **Parameters** | **Response** | **Description** |
|------|-------------|------------|------------|-------------------------------|
| **19** | **ENABLE_MC45** | **---** | **---** | **Activates MC45 mode (machine code in blocks 4 and 5).** |
| 20 | DISABLE_MC45 | --- | --- | Deactivates MC45 mode. |
| 21 | JOY | String: 5 bytes of ZX81 keys | Status | Configures the joystick mapping: up, down, left, right, fire. |
| 27 | SEL_128CHARS | --- | --- | Activates 128-character mode. Equivalent to LOAD \*128C. |
| 28 | SEL_64CHARS | --- | --- | Activates standard 64-character mode. Equivalent to LOAD \*64C. |
| 29 | FULLPAGING | --- | --- | Activates full paging mode (512 KB, 64 pages). |
| 30 | HALFPAGING | --- | --- | Activates simple paging mode (256 KB, 32 pages). |
| 48 | ENABLE_48K | --- | --- | Activates 48 KB extended RAM mode. Equivalent to LOAD \*RAM48.. |
| 49 | DISABLE_48K | --- | --- | Deactivates extended RAM mode. Equivalent to LOAD \*RAM48 STOP. |
| 65 | SEL_256CHARS | --- | --- | Activates 256-character mode (Superfast text only). Equivalent to LOAD \*256C. |
| 68 | ROMLOCK_ON | --- | --- | Locks the block 0 configuration ports (2041-2075, 2090-2099, sprites): writes are ignored. Equivalent to LOAD \*ROMLOCK. |
| 69 | ROMLOCK_OFF | --- | --- | Enables the block 0 configuration ports again. Equivalent to LOAD \*ROMLOCK STOP. |
| 73 | DBG_BREAK | 30 bytes of registers | \-\-- | The program has stopped at a debugger trap: the Z80 sends its registers to the MCU. Internal use of the monitor (Appendix L). |
| 74 | DBG_POLL | 2B: n + n bytes (result) | op, address (2B), n (2B) \[+ data\] | Hands the MCU the result of the previous request and receives the next one (read or write memory, registers, ports\...). Internal use of the monitor (Appendix L). |

Codes 22, 39, 51 and 70 do nothing (they are reserved) and 46 and 47 are disabled in the firmware.

### Speech synthesis commands

| **Code** | **Name** | **Parameters** | **Response** | **Description** |
|------|-----------|---------------|---------|---------------------------------|
| **22** | **BINARY_SAY** | **---** | **---** | **Reserved: does nothing.** |
| 23 | SAY | String: ASCII text | Status | Converts text to phonemes and plays it. With \* as first character: background. Equivalent to LOAD \*SAY. |

### AY / sound commands

| **Code** | **Name** | **Parameters** | **Response** | **Description** |
|------|-----------|-----------------|---------|-------------------------------|
| **24** | **AY_SET_REG** | **1B: register (0-15) + 1B: value** | **---** | **Writes a value to an AY emulator register.** |
| 25 | AY_GET_REG | 1B: register (0-15) | 1B: value | Reads the current value of an AY emulator register. |
| 26 | AY_PLAY | String: channel A + String: B + String: C | Status | Plays up to three simultaneous PLAY strings. With \* in ch A: background. Equivalent to LOAD \*PLAY. |

### VGM commands

| **Code** | **Name** | **Parameters** | **Response** | **Description** |
|------|-----------|--------------|---------|----------------------------------|
| **34** | **PLAY_VGM** | **String: filename** | **Status** | **Opens and starts playing a VGM file in background. Adds .vgm if no extension.** |
| 35 | STOP_VGM | --- | Status | Stops VGM playback and resets the AY emulator. Returns 12 if no VGM is open. |
| 36 | PAUSE_VGM | --- | Status | Pauses VGM playback. Returns 12 if no VGM is open. |
| 37 | CONT_VGM | --- | Status | Resumes paused VGM playback. Returns 12 if no VGM is open. |
| 38 | LOOP_VGM | 1B: mode (0=no loop, 1=loop) | --- | Sets the VGM player loop mode. |

### PEG commands

| **Code** | **Name** | **Parameters** | **Response** | **Description** |
|------|------------|---------------|---------|--------------------------------|
| **40** | **LOAD_PEG** | **1B: address + String: hex data** | **---** | **Loads PEG instructions into generator memory. 2 bytes per instruction in little-endian.** |
| 41 | PLAY_PEG | 1B: thread (0--2) + 1B: address | --- | Starts execution of a PEG program on the indicated thread. |
| 42 | STOP_PEG | 1B: thread (0-2) | --- | Stops and resets the indicated PEG thread. |
| 43 | PAUSE_PEG | 1B: thread (0-2) | --- | Pauses the indicated PEG thread. |
| 44 | CONT_PEG | 1B: thread (0-2) | --- | Resumes the indicated PEG thread. |
| 45 | SDLOAD_PEG | String: name + 1B: address | Status | Loads a .PEB file from SD into PEG memory. Maximum size: 512 bytes. |

### RTC and battery commands

| **Code** | **Name** | **Parameters** | **Response** | **Description** |
|------|--------------|-------------|-------------|----------------------------|
| **50** | **RTC** | **String: date/time (or empty to read)** | **If read: ZX81 String + Status. If write: Status** | **Without params: returns date/time. With params: sets the clock. Formats: YYYY-MM-DD HH:MM:SS.CC / YYYY-MM-DD HH:MM:SS / YYYY-MM-DD / HH:MM:SS.CC / HH:MM:SS / HH:MM.** |
| 52 | BAT | --- | 5 bytes ASCII + Status | Returns RTC battery level as a 5-character string in format V.mmm (ZX81 encoding). |
| 60 | DST_ON | \-\-- | \-\-- | Turns summer time on (LOAD \*SUMMER): +1 h over the UTC offset, in /SYS/NTP.CFG. |
| 61 | DST_OFF | \-\-- | \-\-- | Turns summer time off (LOAD \*SUMMER STOP). |
| 62 | NTP_SETSERVER | String: server | Status | Sets the NTP server in /SYS/NTP.CFG (LOAD \*NTP=\"server\"). Status 3 if the name is empty or could not be written. |
| 63 | NTP_SETOFFSET | 1B: signed hours | Status | Sets the UTC offset in hours in /SYS/NTP.CFG (LOAD \*NTP +n / -n). Status 2 if it could not be written. |
| 64 | NTP_SYNC | \-\-- | \-\-- | Forces a time synchronisation over NTP right now (LOAD \*NTP). Needs the WiFi module. |

### Network commands (NET)

| **Code** | **Name** | **Parameters** | **Response** | **Description** |
|------|----------|------------|--------------|-------------------------------|
| **66** | **NET_READ** | **1B: max (0--255)** | **count (1B) + data\[count\] + avail (1B) + status (1B)** | **Reads up to max bytes received on the socket. count can be 0 even with a live connection --- data arrives in bursts. avail = bytes still pending after this read, saturated at 255. With max=0 this becomes a cheap "anything there?" check that only refreshes status, without transferring data.** |
| **67** | **NET_WRITE** | **1B: count + data\[count\]** | **accepted (1B) + status (1B)** | **Sends count bytes to the socket. accepted may be less than count if the output buffer is full --- the Z80 has to resend the rest.** |

The status field is the same for both commands:

| **Value** | **Meaning**                    |
|-----------|--------------------------------|
| **0**     | not connected                  |
| **1**     | connecting                     |
| **2**     | connected                      |
| **3**     | error / the connection dropped |

# 16. Troubleshooting

## 16.1 Interface Does Not Boot or ZX81 Freezes

| **Symptom** | **Solution** |
|-------------------------|-----------------------------------------------|
| **ZX81 shows nothing on power on** | Check the interface is correctly inserted in the expansion port. Disconnect and reconnect with the ZX81 powered off. |
| **STAT LED does not light up** | Check the SD card is inserted and contains the SYS folder with its complete contents. Without it the interface will not boot. |
| **STAT LED blinks Blue/Red during boot** | Error initialising the SD card or opening /SYS/SDBOOST.ROM. Check it is correctly inserted and formatted in FAT32. |
| **STAT LED blinks Orange/Red during boot** | Error writing ROM to RAM. Check the SYS folder contains the necessary ROM files. |
| **STAT LED blinks Pink during boot** | The MCU is initialising the SD card or waiting for the FPGA. If the blinking does not stop, check the card; it may also point to a hardware problem. |
| **Blank screen or noise** | Make sure the expansion connector pins are not bent or dirty. |
| **ZX81 boots but interface commands do not work** | Check the firmware version with LOAD \*VER. To update, copy firmware.bin to the SD root and power on the ZX81. |

## 16.2 microSD Card Problems

| **Symptom** | **Solution** |
|-------------------|-----------------------------------------------------|
| **The card gives errors when loading** | Check the SD is correctly inserted. Remove and reinsert it. If the error persists, reformat the card in FAT32. If it continues failing, the SD card may be defective. |
| **SD not recognised** | Check it is formatted in FAT32 (not exFAT or NTFS). |
| **Error G when loading a program** | The file does not exist with that name. Use LOAD \*DIR to see exact names. |
| **Error M when saving** | The SD card is full. Use LOAD \*FREE to check available space. |

## 16.3 Clock Loses Time on Power Off

The real time clock is powered by the CR2032 button battery. If the clock systematically loses time when the ZX81 is powered off, the battery probably needs replacing.

Check the charge level with:

> LOAD \*BAT

If the voltage is below approximately 2.5V, replace the battery with a new CR2032. The battery is located on the interface board and can be removed with a thin flat tool.

## 16.4 Joystick Does Not Respond

| **Symptom** | **Solution** |
|------------------|------------------------------------------------------|
| **Joystick does nothing** | Configure the mapping with LOAD \*JOY \"QAOP \" (up/down/left/right/fire) or another mapping depending on the game, before launching the program. |
| **Only some directions work** | Check the configuration string has exactly 5 characters. |
| **Joystick moves but does not fire** | Check the fifth character of the JOY string corresponds to the game\'s fire key. |

## 16.5 Sound Does Not Work

| **Symptom** | **Solution** |
|------------------|------------------------------------------------------|
| **No sound with LOAD \*PLAY** | Check the television or monitor is connected to the interface\'s SCART connector and that the SCART audio channel is not muted. |
| **Speech is not intelligible** | Try short phrases in English. Spell words phonetically if the result is not satisfactory. |
| **VGM does not play** | Check the file is a VGM with AY chip data only. VGMs with other chips are not compatible. |

## 16.6 Firmware Update Errors

| **Symptom** | **Solution** |
|--------------------------|----------------------------------------------|
| **STAT LED blinks Blue/Red on boot with firmware.bin on SD** | Error initialising SD card before update. Remove the SD, check FAT32 format and try again. |
| **STAT LED blinks White/Red after trying to update** | Error during update. The firmware.bin file remains on the SD. Check the file is not corrupted and power on the ZX81 again to retry. |
| **STAT LED stays solid yellow indefinitely** | Update is in progress. Wait at least 2 minutes before considering there is a problem. Do not power off the ZX81. |
| **After update the interface does not respond** | Check with LOAD \*VER that the version is correct. If the interface does not boot, follow the emergency USB recovery procedure described in section 17. |

## 16.7 Using the Debug Console as a Diagnostic Tool

When the STAT LED shows an error but the cause is not clear, the USB-C debug console can provide very valuable additional information.

**How to connect:**

10. Connect a USB-C cable between the interface and the computer.

11. Open a serial terminal program (PuTTY, Tera Term, minicom, the Arduino IDE\'s Serial Monitor\...) and connect to the CH340 COM/serial port with the parameters: 115200 baud, 8N1, no flow control.

12. Power on the ZX81 with the interface connected.

13. Observe the messages that appear in the terminal during boot and normal operation.

The production firmware emits basic status messages that allow identifying which boot phase fails, whether the SD card is recognised correctly, the result of firmware updates and other relevant events.

| **💡** | *For developers: recompiling the firmware with the DEBUG macro active produces much more detailed output, including flash operation progress, AY register status, and the details of each command received from the Z80.* |
|------|------------------------------------------------------------------|

## 16.8 Hardware Test Program --- SD81TEST

SD81TEST checks the interface systematically: memory and mapper, MC45 execution, memory-mapped ports, MCU, RTC, SD card, video (Superfast, Chroma81, sprites, 128/256 characters, 70/80 columns, double buffer, WRX), sound (AY chips, beeper, VGM, PEG and speech), keyboard and joystick, and networking through the WiFi module. Use it to check a freshly assembled interface or to track down a fault. It is in Software.zip, in the SD81/TOOLS/SD81TEST folder: copy the whole folder to the SD card (the five .BIN files, SD81TEST.VGM and SD81TEST.P) and load the program:

> LOAD FAST \"SD81TEST.P\"

The menu groups the tests by category. Automatic tests end with RESULT: OK or RESULT: FAIL; interactive tests draw or play something and ask whether it looks or sounds right (Y/N).

**Automatic run and report:**

In menu 9 (INFO AND SUMMARY), option 2 runs the 21 automatic tests one after another and shows a summary with the result of each. The summary is also saved to SD81TEST.TXT, in the same folder, together with the date and the MCU, ROM and FPGA versions, to compare machines or attach it to a support request.

The memory test (menu 1, option 1) is destructive: it wipes every RAM page that isn\'t a system page (CP/M RAM disks, saved screens\...). That\'s why it isn\'t part of the automatic run. Interactive tests need SLOW mode (the power-on default), and network tests need a configured WiFi module.

# 17. Firmware Update

The SD81 Booster has two independently updatable firmware components: the microcontroller (MCU) and the FPGA.

| **⚠** | *Do not interrupt the update process once started. An incomplete update may leave the interface in a non-operational state.* |
|------|------------------------------------------------------------------|

## 17.1 Microcontroller (MCU) Update

The SD81 Booster incorporates a bootloader that allows updating the firmware without external tools or special cables.

**Requirements:**

- Interface microSD card.

- firmware.bin firmware file, available in the project repository.

**Process:**

14. Download firmware.bin from the project repository.

15. Copy firmware.bin to the root of the microSD card (not in any subfolder).

16. Insert the card in the interface with the ZX81 powered off.

17. Turn on the ZX81. The bootloader will detect the file, perform the update and delete it from the SD when finished.

| **⚠** | *Do not power off the ZX81 or remove the SD card during the update.* |
|------|------------------------------------------------------------------|

Verify the installed version with:

> LOAD \*VER

**RTC initialization:**

Only needed **the first time the MCU is ever programmed** (e.g. a factory-fresh chip), or if the RTC configuration becomes corrupted \-\-- for example due to a problem with the backup battery. **A normal user updating an already-working interface does not need to do this.**

**Caution:** Make sure the CR2032 backup battery is installed and has charge before running this procedure.

1\. Power off the interface.

2\. Press and hold the QuickSilva button (left side of the interface --- the second button from the top, i.e. the one closest to the user).

3\. Power on the interface while keeping the button held, for at least 5 seconds.

4\. Release the button. The STAT LED lights solid yellow for half a second, then solid blue for half a second, and --- if everything goes well --- the interface continues the normal boot process until the STAT LED turns solid green.

The date and time are set to a fixed value in 2025, which you can then update with **LOAD \*RTC** from the ZX81.

**Emergency USB recovery:**

If the interface becomes inoperative, there is a USB-C recovery procedure for advanced users that requires opening the enclosure and manipulating jumper JP7. Detailed instructions are available in the project repository:

https://codeberg.org/Retrostuff/SD81-Booster

## 17.2 FPGA Update

The FPGA (Xilinx Spartan-6 XC6SLX9) loads its configuration on each boot from an auxiliary SPI flash memory (W25Q128). Just like the MCU, the SD81 Booster can reprogram this flash automatically from the microSD card, with no special tools or cables required --- a Xilinx Platform Cable USB and the iMPACT tool are no longer needed.

**Requirements:**

- Interface microSD card.

- SD81.MCS file, available in the project repository.

**Process:**

18. Download SD81.MCS from the project repository.

19. Copy SD81.MCS to the root of the microSD card (not in any subfolder).

20. Insert the card in the interface with the ZX81 powered off.

21. Turn on the ZX81. The system will detect the file, reprogram the FPGA flash, and delete it from the SD when finished.

|  |  |
|:----:|------------------------------------------------------------------|
| **⚠** | *Do not power off the ZX81 or remove the SD card during the update. If the process is interrupted, the system will detect this and automatically retry on the next boot --- the SD81.MCS file is not deleted from the SD until the update has been confirmed to complete successfully.* |

Verify the installed version with:

LOAD \*FPGA

# 18. Glossary

| **Term** | **Definition** |
|--------------|----------------------------------------------------------|
| **Allophone** | Minimal speech sound unit used by the speech synthesiser. The SD81 Booster uses the SP0256 chip allophones. |
| **Block** | 8 KB division of the Z80 address space. The SD81 Booster divides the Z80\'s 64 KB into 8 blocks (0-7). |
| **FPGA** | Programmable logic circuit (Xilinx Spartan-6 XC6SLX9) that implements in hardware the video logic, memory mapper and other interface functions. |
| **FAT32** | Filesystem required by the interface\'s microSD card. Incompatible with exFAT and NTFS. |
| **FAST** | ZX81 BASIC token (SHIFT+F). On the SD81 Booster, activates SD loading/saving mode. |
| **Screen file (HFILE)** | Memory block containing the screen data in Superfast modes. |
| **HRG** | High Resolution Graphics. ZX81 high resolution mode. |
| **MCU** | Microcontroller. The chip that manages the SD, sound, RTC and communication with the Z80. |
| **Page** | 8 KB division of the interface RAM. The 512 KB are divided into 64 pages (0--63) that can be mapped to any block. |
| **PEG** | Programmable Effects Generator. Virtual machine for playing sound effects in the background without using the ZX81 CPU. |
| **RTC** | Real Time Clock. Real time clock incorporated in the SD81 Booster, powered by a CR2032 battery. |
| **SLOW** | ZX81 BASIC token (SHIFT+D). On the SD81 Booster, activates tape (audio) loading/saving mode. |
| **SP0256** | General Instrument speech synthesiser chip, base of the SD81 Booster synthesiser. Also used in the Currah MicroSpeech and The Voice. |
| **Superfast** | Mode where the SD81 Booster hardware manages screen refresh, freeing the ZX81 CPU for other tasks. |
| **T81** | Container file format that groups multiple ZX81 programs. The interface can navigate its content as if it were a directory. (alpha stage) |
| **Token** | In ZX81 BASIC, each reserved word is stored as a single byte. Entered with SHIFT key combinations. |
| **VGM** | Video Game Music. File format for music that the SD81 Booster can play in the background using the AY emulator. |
| **Inverse video** | ZX81 display mode where background and character swap colours. Activated with SHIFT+9 before the character. |

# 19. Firmware Version History

| **Version** | **Date** | **Main changes** |
|---------|---------|------------------------------------------------------|
| **1.0** | 2025 | First public release. |
| **1.1** | 07/2026 | Update check and install from the WiFi module\'s web page; module diagnostic log on the SD card. |
| **1.2** | 09/2026 | Hardware sprites, Superfast fine scroll, 256 definable characters; Chroma81 colour and joystick fixes. |
| **1.3** | 09/2026 | Modem-style network bridge (BBS/telnet, AT commands), 70 and 80 column modes, MC45 in blocks 6 and 7, alternative screen and attributes, and CP/M 3. |
| **1.4** | 09/2026 | EightyOne snapshots (LOAD \*Z81), LOAD \*ROMLOCK and fix for border garbage with WRX games. |
| **1.5** | 09/2026 | TELNET terminal and SD81TEST test program. FPGA: synchronous write capture and FRAMES reads in Superfast. MCU: DEL with absolute paths and reading AY registers 14 and 15. |
| **1.6** | 10/2026 | Hardware debugger (Appendix L): on-screen display on the ZX81, symbols, trace and history, console and panels in the browser; full snapshots with LOAD \*Z81. Simulated interrupts in the FPGA. ROM: PLOT and TAB in the 70- and 80-column modes (thanks to Kelly Abrantes Murta for reporting the PLOT bug). MCU: sound is silenced while a snapshot loads; the WiFi module web server is smoother. New Appendix K with the EightyOne emulator guide. |
| **1.7** | 10/2026 | Network turn-based games (section 9.9 and Appendix M): Connect 4 and chess with clocks, drawn in high resolution, which save the game to the SD card and can be carried on another day. WiFi module: MQTT, SHA-256, HMAC and random-number AT commands. 64 sprites, up to 12 per line. Debugger: screen capture and ZX81 keyboard in the web page, sym !, and CP/M. LOAD \*Z81 only through the debugger monitor (report P; the MCU command 70 is gone). The WiFi module\'s update file is now ESP32FW.BIN and everything can be updated in one go. 32-bit WAV files play correctly. Versions: STM32 2.7, ROM 1.8, FPGA 1.6, WiFi 1.4. |
| **1.8** | 11/2026 | 160x100 256-colour and 160x200 16-colour video modes (with window, 40x25 text and sprites), 16-colour palette and ring scroll of both (Appendix F). 4-bits-per-pixel sprites with a graphic sheet and up to 127 extra sprites (Appendix H). Hardware fine scroll and scroll engine in native HiRes and Spectrum. BMP and JPG image viewer from the explorer. Network Scrabble (English and Spanish) and SPORTS (tennis, hockey and squash over the network). Paths with \"..\" in LOAD, SAVE and LOAD THEN PRINT. The joystick no longer pauses the debugger and VGM music no longer lags. Versions: STM32 2.8, ROM 1.9, FPGA 1.7, WiFi 1.5. |
| **1.9** | 12/2026 | Bluetooth mouse, keyboard and gamepad (section 9.10 and Appendix N), with mouse support in the explorer, the editor, the network games and other programs. CS/DS/ES/SS segments for the Z80 (Appendix O). Sprites in the 70- and 80-column modes. ESTELA and SOLITARIO games and SCUMM interpreters (section 13). The joystick configuration is saved in /SYS/JOYPAD.CFG. PLAY accepts = as sharp and looping VGM files return to the loop point of their header. Versions: STM32 2.9, ROM 2.0, FPGA 1.8, WiFi 1.6. |
| **1.9.1** | 12/2026 | Updating from the web page also works with Bluetooth devices enabled: checking for updates restarts the WiFi module without Bluetooth, which comes back after a power cycle. If the check fails, the page shows the cause. Versions: STM32 2.9, ROM 2.0, FPGA 1.8, WiFi 1.7. |

| **ℹ** | *This history will be updated with each new firmware version. Check the project repository for the complete changelog.* |
|------|------------------------------------------------------------------|

# 20. References

## The SD81 Booster Project

**Official repository** --- source code, firmware, schematics and technical documentation:

https://codeberg.org/Retrostuff/SD81-Booster

**Va de Retro** --- Spanish retrocomputing forum where a previous version of the interface was announced:

https://www.va-de-retro.com/foros/portal

## Tools

**STM32CubeProgrammer** --- STM32 MCU programming tool, needed for USB recovery in emergencies:

https://www.st.com/en/development-tools/stm32cubeprog.html

## Technical Reference Documentation

**SP0256-AL2 speech synthesiser chip** (General Instrument) --- datasheet for the chip on which the SD81 Booster speech synthesiser is based:

https://rarewaves.net/wp-content/uploads/2018/09/SP0256-AL2.pdf

**Chroma81 interface** --- documentation for the ZX81 colour interface whose functionality the SD81 Booster implements. The original link is no longer available; it can be found in web archives:

http://www.fruitcake.plus.com/Sinclair/ZX81/Chroma/ChromaInterface_Documentation.htm

**.P and .P81 file format** --- technical specification of the ZX81 program formats:

https://k1.spdns.de/Develop/Projects/zasm/Info/O80%20and%20P81%20Format.txt

**VGM format specification** (Video Game Music) --- file format for music used by the interface VGM player:

https://vgmrips.net/wiki/VGM_Specification

## ZX81 ROM

The SD81 Booster includes a modified ROM based on the original ZX81 disassembly. Credits:

**Geoff Wearmouth** --- commented ZX81 ROM disassembly (preserved at archive.org):

https://web.archive.org/web/20150815035607/http://www.wearmouth.demon.co.uk/zx81.htm

**Tomaž Šolc** --- preservation of the disassembly:

https://www.tablix.org/\~avian/spectrum/rom/

## Project Credits

- Hardware design and MCU firmware: Alejandro Valero (wilco2009)

- Z80 code / Modified ROM: Pedro Gimeno (pgimeno)

# Appendix A --- Complete PLAY Command Reference

## Duration Table

| **Value** | **Name**                  | **Duration at 60 bpm** |
|-----------|---------------------------|------------------------|
| **1**     | Semiquaver (1/4 crotchet) | 0.25 s                 |
| **2**     | Dotted semiquaver         | 0.375 s                |
| **3**     | Quaver (1/2 crotchet)     | 0.5 s                  |
| **4**     | Dotted quaver             | 0.75 s                 |
| **5**     | Crotchet                  | 1 s                    |
| **6**     | Dotted crotchet           | 1.5 s                  |
| **7**     | Minim (2 crotchets)       | 2 s                    |
| **8**     | Dotted minim              | 3 s                    |
| **9**     | Semibreve (4 crotchets)   | 4 s                    |
| **10**    | Semiquaver triplet        | 0.0833 s               |
| **11**    | Quaver triplet            | 0.1667 s               |
| **12**    | Crotchet triplet          | 0.3333 s               |

## Envelope Table (W)

The number after W is written as is into register R13 of the AY (it is not the ZX Spectrum effect numbering).

| **Code**   | **Shape**        | **Description**                 |
|------------|------------------|---------------------------------|
| **W0--W3** | \\\|\_\_\_\_\_\_ | Decay then stay off             |
| **W4--W7** | /\|\_\_\_\_\_\_  | Rise then stay off              |
| **W8**     | \\\|\\\|\\\|\\\| | Repeated decay                  |
| **W9**     | \\\|\_\_\_\_\_\_ | Decay then stay off             |
| **W10**    | \\/\\/\\/\\      | Decay then rise, repeat         |
| **W11**    | \\\|‾‾‾‾‾        | Decay, then hold at full volume |
| **W12**    | /\|/\|/\|/\|     | Repeated rise                   |
| **W13**    | /‾‾‾‾‾‾          | Rise, then hold at full volume  |
| **W14**    | /\\/\\/\\/       | Rise then decay, repeat         |
| **W15**    | /\|\_\_\_\_\_\_  | Rise then stay off              |

## Complete Command Table

| **Parameter** | **Description** |
|----------------|--------------------------------------------------------|
| C..B | Note in current octave |
| Inv(C..B) | Note in next octave (inverse video) |
| = | Sharpens the next note |
| \$ | Flattens the next note |
| £ | Rest (SHIFT + SPACE) |
| 1..12 | Duration from this point (default 4) |
| N / space | Number separator |
| O\<n\> | Octave (0--8, default 4) |
| T\<n\> | Tempo in bpm (60-240, default 120); applies to all three channels |
| V\<n\> | Volume (0--15) |
| W\<n\> | Turns the envelope with that shape on for the channel (0--15) |
| U | Turns the envelope off for the channel. |
| X\<n\> | Sets envelope ramp time (0--65535; 6927 ≈ 1 second). |
| M\<n\> | Ignored |
| ( ) | Repeat enclosed section once more |
| ) | Repeat from start indefinitely |
| H | Forces termination of the entire PLAY command. |
| \* | (Channel A only) Background playback |

# Appendix B --- PEG Effects Generator Reference

The PEG is a 16-bit virtual machine with access to the 16 AY chip registers (R0--R15) and 16 general purpose variables (V0--V15). It supports up to 3 parallel execution threads and up to 256 16-bit words of program memory.

| **Instruction** | **Encoding** | **Description** |
|----------------|--------------|-------------------------------------------|
| LD R,XX | 0R XX | Load register with 8-bit value |
| ADD R,XX | 1R XX | Add 8-bit value to register |
| LD V,XX | 2R XX | Load variable with 8-bit value (rest zeros) |
| ADD V,XX | 3R XX | Add 8-bit value to variable |
| LD R,R | 40 RR | Load register from another register |
| LD R,V | 41 RV | Load register from variable |
| LD V,R | 42 VR | Load variable from register |
| LD V,V | 43 VV | Load variable from another variable |
| ADD V,V | 44 VV | Add second variable to first |
| SUB V,V | 45 VV | Subtract second variable from first |
| ADC V,V | 46 VV | Add with carry |
| SBC V,V | 47 VV | Subtract with carry |
| NOT V,V | 48 VV | First var = bitwise NOT of second |
| AND V,V | 49 VV | Bitwise AND |
| OR V,V | 4A VV | Bitwise OR |
| XOR V,V | 4B VV | Bitwise XOR |
| MUL V,V | 4C VV | Multiply (32-bit result split across two vars) |
| DIV V,V | 4D VV | Divide (quotient + remainder in next var) |
| SHL V,X | 4E VX | Shift left |
| SHR V,X | 4F VX | Shift right |
| MUL V,XX | 5V XX | Multiply variable by constant |
| DIV V,XX | 6V XX | Divide variable by constant |
| SUB V,XX | 7V XX | Subtract constant from variable |
| DJNZ V,XX | 8V XX | Decrement and jump by offset if not zero |
| WAIT XXX | 9X XX | Wait given milliseconds |
| WAIT V | A0 0V | Wait time specified in variable |
| HALT | A0 10 | Stop effect |
| JR XX | A1 XX | Jump by offset |

| **ℹ** | *Jump offsets are relative to the next instruction. The PEG assembler included in the repository handles this automatically.* |
|------|------------------------------------------------------------------|

# Appendix C --- Speech Synthesiser Dictionary

The synthesiser is based on the SP0256 phonemes from General Instrument (Currah MicroSpeech, The Voice). Text is analysed left to right looking for the longest possible match in the dictionary. Recognised words sound better than letter-by-letter phonetic decomposition.

## Recognised Words (selection by length)

13-character words: INVESTIGATORS, IRRESPONSIBLE

12-character words: INVESTIGATOR

11-character words: INVESTIGATE

10-character words: CORRECTING

9-character words: COGNITIVE, CORRECTED, SEPTEMBER, SINCERELY, SINCERITY, INTERFACE

8-character words: CHECKERS, CHECKING, COMPUTER, CORRECTS, DAUGHTER, DECEMBER, EIGHTEEN, FEBRUARY, FREEZERS, FREEZING, NINETEEN, NOVEMBER, PLEDGING, SATURDAY

7-character words: BOOSTER, CHECKED, CHECKER, CORRECT, FREEZER, JANUARY, MINUTES, OCTOBER, PLASTIC, SIXTEEN, TUESDAY, COLLIDE

6-character words: AUGUST, COOKIE, EQUALS, EXTENT, FRIDAY, FROZEN, MONDAY, SUNDAY, TALKED, TALKER, TWENTY

5-character words: APRIL, CHECK, CROWN, EIGHT, EQUAL, ERROR, FIFTY, HELLO, MARCH, MONTH, SIXTY, TALKS, THREE, WORLD

4-character words: DATE, FIVE, FOUR, HAVE, JUNE, NINE, RAYS, TALK, THIS, TIME, WHAT, WHOA, WILL, ZX81

3-character words: ACK, ACT, ADD, AMP, ASH, ASK, BAD, BED, BIG, BOX, BUT, CAR, END, EST, GET, HAS, HIM, ICK, IMP, ING, INK, JOB, KEY, MAY, NOT, NOW, OLD, OUR, OUT, RAY, RED, SIX, SUN, TEN, THE, TOP, TWO, USE, WAY, WHO, WHY, YES, YET, YOU, and many more.

## Punctuation and Pauses

| **Character** | **Effect**   |
|---------------|--------------|
| Space         | Short pause  |
| ,             | Medium pause |
| ; :           | Long Pause   |

## Direct Allophones (advanced use)

Pauses: PA1, PA2, PA3, PA4, PA5

Vowels: AA, AE, AO, AR, AW, AX, AY, EH, ER1, ER2, EY, IH, IY, OW, OY, UH, UW1, UW2, XR, YR

Consonants: BB1, BB2, CH, DD1, DD2, DH1, DH2, EL, FF, GG1, GG2, GG3, HH1, HH2, JH, KK1, KK2, KK3, LL, MM, NG, NN1, NN2, OR, PP, RR1, RR2, SH, SS, TH, TT1, TT2, VV, WH, WW, YY1, YY2, ZH, ZZ

# Appendix D --- Memory Paging System

## Initial Page Assignment

| **Block** | **Default page** | **Range / Use**             |
|-----------|------------------|-----------------------------|
| **0**     | 0                | 0000--1FFF (ROM, read only) |
| **1**     | 1                | 2000--3FFF (ROM Extension)  |
| **2**     | 2                | 4000--5FFF (Main RAM)       |
| **3**     | 3                | 6000--7FFF (Main RAM)       |
| **4**     | 4                | 8000--9FFF (Extra RAM)      |
| **5**     | 5                | A000--BFFF (Extra RAM)      |
| **6**     | 2                | C000--DFFF (Block 2 mirror) |
| **7**     | 3                | E000--FFFF (Block 3 mirror) |

## Use Rules

- Block 0 is always read only. Blocks 1--7 are read/write.

- The same page can be mapped to more than one block simultaneously.

- Blocks 6 and 7 must mirror blocks 2 and 3 respectively for the video system to work. Exception: if the display file is entirely in block 2, block 7 can be freely mapped; if entirely in block 3, block 6 can be freely mapped.

- Blocks 4 and 5 can always be mapped to any page.

- Due to ZX81 hardware quirks, blocks 4--7 can only be used for data, not to execute code (except with MC45 mode active for blocks 4 and 5).

## ROM Modification

It is possible to modify the ROM by mapping page 0 to any write-enabled block and making changes there. The ROM can also be completely replaced by loading new content into a page and mapping it to block 0.\
\
**Machine Code Execution Restriction**

By default, any instruction in blocks 4--7 whose opcode has bit 6 equal to 0 (opcodes 0--63 and 128--191) is replaced by a NOP by the ZX81 hardware. MC45 mode (section 11.3) removes this restriction for blocks 4 and 5.

**Simple vs. Full Paging Mode**

**Simple mode (up to 256 KB):** uses bits D2--D0 of port E7h for the block and bits D7--D3 for the page (0--31).

**Full mode (up to 512 KB):** uses the instruction OUT (C),r with the page in B (0--63). Changed via the FULLPAGING/HALFPAGING MCU commands.

# Appendix E --- Chroma81 Interface Port (7FEFh)

The SD81 Booster implements the Chroma81 colour interface through port 7FEFh (01111111 11101111 in binary). This port can be read and written.

## Writing (OUT 7FEFh)

Allows you to set the color mode and border color:

| **Bits** | **Function**                                         |
|----------|------------------------------------------------------|
| **7--6** | Reserved for future use. Always at 0.                |
| **5**    | Activate color mode: 1 = color on.                   |
| **4**    | Colour mode: 0 = character code, 1 = attribute file. |
| **3**    | Border color brightness bit.                         |
| **2--0** | Border color in GRB (Green-Red-Blue) format.         |

### Border colour format (bits 2-0, GRB format)

| **Value (GRB)** | **Color** |
|-----------------|-----------|
| **000**         | Black     |
| **001**         | Blue      |
| **010**         | Red       |
| **011**         | Magenta   |
| **100**         | Green     |
| **101**         | Cyan      |
| **110**         | Yellow    |
| **111**         | White     |

## Reading (IN 7FEFh)

Allows detecting whether colour mode is available and reading VSync status:

| **Bit** | **Function** |
|------|------------------------------------------------------------------|
| **7--6** | Not used (reserved). |
| **5** | 0 = colour modes available. Always 0, indicating colour mode is always active. |
| **4--1** | Not used (reserved). |
| **0** | VSync interrupt status. 1 = the electron beam is in the vertical blanking period (screen painted). |

| **ℹ** | *Reading bit 5 as 0 allows programs to automatically detect the presence of the Chroma81 interface and activate colour modes if available.* |
|------|------------------------------------------------------------------|

Equivalent command:

LOAD \*COLOR : REM enable colour, border white (7) by default

LOAD \*COLOR \<colour\> : REM enable colour, border = \<colour\> (0-15)

LOAD \*COLOR \<colour\>,\<mode\> : REM colour = \<colour\> (0-15), Chroma mode = \<mode\> (0-1)

LOAD \*COLOR STOP : REM disable colour

(equivalent to the OUT 7FEFh above; sets bit 5 and the character-code mode automatically. **\<colour\>** is the port's low 4 bits, brightness + GRB combined into 0-15. **\<mode\>** is optional (0 = character-code colour table, 1 = attribute file; 0 if omitted). Mode 1 is only implemented in hardware for the Superfast submodes: in native mode (Superfast off) it has no real effect.

**VSync synchronisation:**

Bit 0 allows the CPU to wait until the screen has finished painting before updating its content, avoiding flicker and visual artefacts. Many ZX Spectrum games used the HALT instruction or an interrupt routine to synchronise with VSync; on the SD81 Booster this mechanism is the direct equivalent for that functionality:

> ; Wait for start of VSync
>
> WAIT: in a,(\$AF)
>
> rrca ; bit 0 to carry
>
> jr nc,WAIT ; if carry=0, screen still painting
>
> ; screen refresh complete, safe to update video

# Appendix F --- Superfast and Spectrum Modes

## The Video Problem in the Original ZX81

The ZX81 in SLOW mode manages video by software: during screen refresh, the CPU must execute NOP instructions while the hardware generates the video signal, consuming a significant fraction of processor time.

## Superfast Mode

In Superfast mode, the interface hardware takes control of the data bus during screen refresh, placing video data directly without CPU intervention. This frees the processor completely for other tasks.

Before activating the mode it is necessary to indicate the screen file address (HFILE):

> POKE 2043, HFILE_low : REM low byte of screen file address
>
> POKE 2044, HFILE_high : REM high byte of screen file address

The three Superfast mode variants are selected by POKEing address 2045:

| **POKE** | **Mode** |
|------------------|------------------------------------------------------|
| POKE 2045, 170 | Superfast text (standard text mode, accelerated) |
| POKE 2045, 171 | Superfast HiRes native (high resolution in ZX81 format) |
| POKE 2045, 172 | Superfast HiRes Spectrum (high resolution in Spectrum format) |
| POKE 2045, 173 | Superfast 70-column text |
| POKE 2045, 174 | Superfast 80-column text |
| POKE 2045, 85 | Deactivate Superfast mode |

Equivalent commands:

LOAD \*SFAST : REM Superfast text mode

LOAD \*SFHR \<address\> : REM Superfast native HiRes, HFILE = \<address\>

LOAD \*SFSP \<address\> : REM Superfast Spectrum HiRes, HFILE = \<address\>

LOAD \*SFAST STOP : REM disable (equivalent to \*SFHR STOP / \*SFSP STOP)

(equivalent to the POKEs above, for machine-code use). **LOAD \*SFHR** and **LOAD \*SFSP** write HFILE (2043/2044) and enable the mode in a single step; HFILE is not needed for **LOAD \*SFAST** since text mode does not use extended RAM.

## Fine Horizontal Scroll (Superfast)

All three Superfast submodes support a fine horizontal scroll offset of 0 to 7 pixels, which advances the character/attribute/pixel fetch sequence by that many pixels on every row:

POKE 2090, \<offset\> : REM fine scroll offset, 0-7 pixels

Equivalent command:

LOAD \*SCROLL \<offset\> : REM equivalent to POKE 2090

The offset applies equally to all three Superfast submodes (text, native HiRes and Spectrum HiRes); it has no effect in native mode. In Superfast text mode, the pixel gap left at the right edge of each row is filled by the DFILE's NEWLINE byte (position 32 of each row, unused in this mode): software is responsible for writing whatever content should appear there as the scroll advances. This happens whether or not colour is enabled (the character fetch itself does not depend on Chroma); the only thing that can vary with the Chroma mode is the colour this extra column is shown in, and only in mode 1 (attribute file), which does not compute this column's colour correctly. In the other submodes (native HiRes and Spectrum HiRes) that gap does not have a defined content yet.

The scroll can be turned on or off per row, to keep markers or a score line fixed while the rest of the screen scrolls. Each text row (0-23) has one bit in one of three 8-bit registers:

POKE 2091, \<map\> : REM rows 0-7 (bit0=row 0)

POKE 2092, \<map\> : REM rows 8-15

POKE 2093, \<map\> : REM rows 16-23

Bit=1 means that row is shifted by the **LOAD \*SCROLL** offset; bit=0 keeps that row fixed. By default (after a reset) all three registers are 255 (every row scrolls), matching the behaviour before this register existed. Equivalent command:

LOAD \*SCROWS \<lo\>,\<mid\>,\<hi\> : REM equivalent to POKE 2091/2092/2093

(equivalent to the three POKEs above in a single step; each argument is a plain byte, 0-255).

## Hardware Scrolling (Native HiRes and Spectrum)

The fine scroll of POKE 2090 moves the image 0 to 7 pixels, but whatever is uncovered has to be written by the program. Hardware scrolling completes it in the Superfast native HiRes and Spectrum modes (not in text): the screen becomes a window over memory, with fine X (POKE 2090) and fine Y (0 to 7 lines), plus a column 33 and a row 25 that are not in the bitmap but in input buffers. When the fine value wraps, a command to the FPGA moves memory by one byte (or one text row) and the Z80 only has to regenerate what enters at the side.

It is driven through port \$3FEF (the debugger\'s port, Appendix L), with BC = \$3FEF: first write the register number and then the data.

| **Operation** | **What it does** |
|-----------------------------|-------------------------------------------|
| **OUT (C),A with A=\$40, then with A=n** | fine Y = n (0-7) |
| **OUT (C),A with A=\$41, then with A=n** | engine command: 1 left, 2 right, 3 up, 4 down |
| **OUT (C),A with A=\$42, then with A=n** | top row of the vertical region (0-23) |
| **OUT (C),A with A=\$43, then with A=n** | bottom row of the vertical region (0-23) |
| **OUT (C),A with A=\$20, then IN A,(C)** | engine status: bit 7 busy, bit 6 command pending, bit 5 running |

- **Vertical region:** only the rows from the top one to the bottom one move vertically; the others stay fixed (markers, score). Horizontally the row mask of POKE 2091-2093 applies.

- **Input buffers:** the Spectrum mode uses \$1B00-\$1E48 of the screen block; native HiRes uses \$1800-\$1A06, both in the bitmap and in the mode 0 attribute area (\$C000 onwards). In mode 1 attributes (8x8) column 33 is the NEWLINE gap and row 25 is row 24 of the grid. They take what used to be spare in the 8 KB block.

- **Horizontal movement:** with fine at 7 (or at 0 when going right), the Z80 sends command 1 or 2 and the FPGA moves memory by one byte (the bitmap and the attributes, respecting the row mask); in the next frame, now free, fine is set to 0 (or to 7) and the Z80 fills the buffer of the side it enters from. The byte that leaves is kept in the buffer of the opposite side, so going back and forth does not force a regeneration.

- **Vertical movement:** commands 3 (the content goes up) and 4 (down) move one text row (8 lines) of the region, with its attributes and the side columns. Send 3 with fine Y at 7 (4 with fine at 0) and in the next frame set fine to 0 (or 7) and fill the input buffer.

- **Warnings:** the engine works during the screen blanking, from line 254, and takes up to 1.5 ms. A command sent while the engine is busy is ignored and the Z80 must not write to the screen while it runs. After the first movement the Z80\'s RAM and what is shown no longer match: the screen is write-only. With double buffering, the HiRes attributes do not go through it (only the bitmap).

Examples: EXAMPLES/SCROLLT (Spectrum), SCROLLH (native HiRes) and SCROLLM (horizontal and vertical movement, with diagonals).

## Alternative Screen Address (Superfast)

The Superfast text submodes (32, 70 and 80 columns) normally take the screen address from the D_FILE system variable (16396/16397), just like native mode. The SD81 Booster lets you replace that address with another one, without touching D_FILE, via an alternative register:

> POKE 2096, \<addr_low\> : REM low byte of the alternative address
>
> POKE 2097, \<addr_high\> : REM high byte
>
> POKE 2098, 170 : REM enables the alternative register
>
> POKE 2098, 85 : REM disables it, back to D_FILE

While the alternative register is disabled (the default, both right after a reset and after POKE 2045,85), the behaviour is exactly the same as before: nothing changes for existing software. Once enabled with POKE 2098,170, the Superfast screen is read from the address given in 2096/2097 instead of D_FILE, without BASIC or the ROM routines (which keep using D_FILE for their own purposes) noticing the change.

This makes it possible, for example, to keep two screens in memory and switch which one is displayed without having to move D_FILE back and forth every frame.

**Important:**

Returning to native video mode (POKE 2045,85) automatically disables the alternative register, so that "standard mode" always means the usual behaviour. Switching between the different Superfast submodes (POKE 2045,170/171/172/173/174) does not disable it: if it was on, it stays on.

## Alternative Attribute Table (Chroma Mode 1, Superfast)

Normally, Chroma mode 1 (attribute file) places the colour table at the same address as the screen but with bit 15 forced to 1, i.e. \$8000 away from D_FILE (or the alternative address from the previous section, if enabled). The SD81 Booster lets you decouple this table too, with the same mechanism:

> POKE 2059, \<base_low\> : REM low byte of the attribute table
>
> POKE 2060, \<base_high\> : REM high byte
>
> POKE 2061, 170 : REM enables the alternative table
>
> POKE 2061, 85 : REM disables it, back to the usual behaviour

Disabled (the default), mode 1 keeps working exactly as before. Enabled with POKE 2061,170, the colour table is no longer tied to the screen position: it can live at any 16-bit address, without the modulo-32K limit that forcing bit 15 imposed. The table uses the same row/column arithmetic as the screen (including the initial padding byte), so software can reuse the same position calculation for both.

This register is independent from the one in the previous section: you can enable the alternative screen address without enabling this one, or the other way round, though normally both will be used together for full control over where each thing lives.

**Important:**

Just like the alternative screen address, returning to native video mode (POKE 2045,85) also disables this register automatically.

## Spectrum Mode

Spectrum mode (POKE 2045,172) reorders screen lines to match the ZX Spectrum screen organisation, facilitating the conversion of programs between both platforms and enabling the loading of .SCR files directly.

| **⚠** | *In Spectrum mode, the Spectrum beeper and edge port (ULA write port = FBh) is emulated, where bits 2--0 control the edge color and bits 4--3 control the beeper. In this mode, the FBh port is occupied and compatibility with the ZX Printer is lost.* |
|------|------------------------------------------------------------------|

## Border control

**Change border attributes:**

> POKE 2046, \<attr\>

**Define and activate a border pattern:**

It is possible to define an 8-byte pattern that will be repeated along the screen border, allowing it to be completely filled with a custom design:

> POKE 2048, byte0 : REM first byte of pattern
>
> POKE 2049, byte1
>
> \...
>
> POKE 2055, byte7 : REM last byte of pattern
>
> POKE 2047, 170 : REM activate border pattern
>
> POKE 2047, 85 : REM deactivate border pattern

**ULA port in Spectrum mode (FBh):**

| **Bits** | **Function**   |
|----------|----------------|
| **4--3** | Beeper control |
| **2--0** | Border color   |

Equivalent command (pattern ink + Spectrum-mode border):

LOAD \*BORDER \<colour\> : REM pattern ink (0-15) and Spectrum-mode border (bits 2-0)

(equivalent to **POKE 2046,\<colour\>** plus the ULA port FBh above in a single step; it does not enable the pattern by itself, **POKE 2047,170** is still needed. The native-mode border background colour is set with **LOAD \*COLOR**, not this command.)

## VSYNC Synchronisation

On the ZX Spectrum, many games used the HALT instruction or an IM1/IM2 interrupt routine to synchronise with the vertical screen scan and achieve smooth animations without flickering.

On the SD81 Booster this functionality is replaced by reading bit 0 of port AFh, which reflects the status of the vertical sync interrupt (VSYNC). The CPU can wait for this bit to synchronise with the start of screen refresh without needing interrupts or HALT.\
Bits 6..1 are the VSYNC counter since the last read and bit 0 on read indicates the instantaneous state of VSYNC)

## Double buffering (present-blit)

### How the interface generates the image (without double buffering)

All of the system\'s RAM (up to 512 KB) lives in a single external memory chip (the \*\*SRAM\*\*), organised in 8 KB pages that get assigned to the Z80\'s 8 memory blocks through the mapper (E7h). The video circuit, however, does \*\*not\*\* read that SRAM directly --- doing so would make it compete with the CPU for the same memory chip on every cycle. To avoid that, the interface keeps an \*\*internal video memory\*\* (64 KB) inside the FPGA itself, acting as a \*\*mirror\*\* of the 8 blocks: every time the CPU writes a byte to the SRAM, that same byte is automatically copied into the mirror. The video circuit always generates the image by reading this internal mirror, never the SRAM.

The mirror is faithful at all times --- too faithful, in fact: if at some instant the CPU has just erased a sprite, the mirror already reflects the empty gap, and if the video beam happens to scan that area right then, it draws that gap. Because the CPU and the video circuit share the same \"live\" data, the beam can catch intermediate drawing states --- hence the flicker and tearing that double buffering is meant to fix.

### What double buffering changes

POKE 2057, 168+B : REM enable double buffer; front buffer = block B (0-7)

POKE 2057, 85 : REM disable double buffer

When enabled, the interface stops keeping the real-time mirror **only for block B** of the internal video memory (every other block of the mirror keeps working as before). From that point on:

- The video circuit stops looking at the HFILE block\'s mirror (the usual screen) and starts looking at block B\'s mirror instead.

- Block B\'s mirror is **no longer updated write by write**. On every vertical blanking (VSYNC), the hardware copies, byte by byte, the entire current content of the HFILE block\'s mirror into block B\'s mirror in one go. Between one VSYNC and the next, block B\'s mirror stays **frozen**: it is a fixed snapshot, not a live reflection.

**The part that trips people up --- read it twice:** logical block B still exists as normal SRAM too, just as accessible and writable by the CPU as any other block. But while double buffering is active, **that SRAM has no relation whatsoever to what you see on screen** --- it is that block\'s internal mirror that stops reflecting it. Whatever you write to block B\'s SRAM will not show up in the image, and what you see on screen is not that SRAM but the snapshot the FPGA refreshed at the last VSYNC, copied from the HFILE block. That is why block B should be treated as \"reserved for the hardware\" while double buffering is active, even though you can technically still use it as RAM for unrelated things (variables, code) that have nothing to do with the screen.

Put differently, three different things coexist under the same block number, and they should not be confused:

| Layer | What it contains | Who updates it |
|------------------------|------------------|-------------------------------|
| Physical SRAM of block B | The system\'s real memory (8 KB) | The CPU, on every normal read/write |
| Internal mirror of block B --- double buffer OFF | A live copy of that SRAM | Automatically, byte by byte, on every CPU write |
| Internal mirror of block B --- double buffer ON | A frozen snapshot of the HFILE block | Only the FPGA, all at once, once per VSYNC |

The practical result:

- The screen always shows a **complete snapshot** taken at the last VSYNC: erases or half-drawn sprites are never visible.

- The program always draws on **a single surface** (the usual HFILE page): no page swapping, no \"redraw what changed two frames ago\" bookkeeping.

- Reading back from the screen (the HFILE page, not block B) always returns the last value written --- coherent read-modify-write.

**Correct usage:** wait for the rising edge of VSYNC (bit 0 of port AFh) and do all erasing/drawing right after. From that moment you have about **16 ms** before the hardware takes the next snapshot (the copy starts right after the visible area ends). If drawing takes longer, the snapshot may capture an intermediate state --- the same behaviour as a classic double buffer.

**Choosing the front block (B):** since that block\'s mirror stops reflecting its SRAM, **no video element** (HFILE, DFILE, Chroma81 attributes) must point to it while double buffering is active --- its mirror would no longer be able to display them. Recommended blocks: **4 or 5** (\$8000-\$9FFF / \$A000-\$BFFF, whichever does not hold your HFILE). Avoid: 0 (text-mode ROM glyphs), 1 (chr RAM), 2-3 (DFILE), 6-7 (Chroma81 attributes). If the front block matches HFILE\'s block, the display freezes permanently: the blit just copies the block onto itself every VSYNC (no effect), and the write mask permanently blocks your new drawing from ever reaching the mirror \-\-- the SRAM does get updated, but none of it ever becomes visible.

**Note:** in native HiRes mode only the bitmap is double-buffered; attributes (the \$C000 area) are read live. In Spectrum mode the whole block is double-buffered (bitmap + attributes). Text mode does not use the double buffer.

**Typical setup** (HFILE at \$8000 = block 4, front at block 5):

POKE 2043,0 : REM HFILE low

POKE 2044,128 : REM HFILE high (\$8000)

POKE 2045,172 : REM Superfast Spectrum HiRes

POKE 2057,173 : REM double buffer ON, front = block 5 (168+5)

Equivalent command:

LOAD \*DBUF 5 : REM double buffer ON, front = block 5

LOAD \*DBUF STOP : REM double buffer OFF

**I/O port control (pseudo-block 8):** POKE 2057 stops working once a program has disabled the control-POKE window by writing to 2056 (\"flat RAM\" mode, e.g. CP/M). For those cases the double buffer can also be controlled through the **mapper port (E7h)** using the fictitious block 8:

ld a,08h ; pseudo-block 8

ld b,32+5 ; value: bit5=enable, bits2:0=front block (here 5)

ld c,0e7h

out (c),a ; double buffer ON, front = block 5

ld b,0 ; value 0 = disable

out (c),a

This path is available when **full paging** mode is active or after writing to 2056. Restriction: in half paging after 2056, do not assign an odd page to block 0 through the mapper port (that data pattern, x8h, matches pseudo-block 8).

**MANUAL mode: double buffering without an automatic copy**

In addition to the AUTO mode described above (with an automatic blit on every VSYNC), there is a **MANUAL mode** where the FPGA copies nothing: the Z80 itself draws the whole frame directly into whichever block is not currently the front, and only switches which of the two blocks is shown. This saves the cost of the automatic copy (\~630 µs per frame), at the price of the Z80 having to redraw the whole frame itself (workable in Superfast modes, where the CPU is free from video refresh). Unlike AUTO mode, there is no single HFILE that the FPGA copies here: you need two real blocks (for example 4 and 5).

POKE 2057, 200+B : REM double buffer ON, MANUAL mode; front = block B (0-7)

The values 168+B (AUTO mode) and 200+B (MANUAL mode) share the same POKE 2057; use 85 to disable in either case.

**Typical use:**

1\. Pick two real blocks for the two buffers (e.g. 4 and 5). HFILE is irrelevant to this mechanism while double buffering is active.

2\. Enable it with the starting block as front (POKE 2057, 200+4) and draw the first frame into the other block (5).

3\. Every frame: draw the whole frame into whichever block is not the current front; wait for VSYNC (bit 0 of port AFh); switch the front with POKE 2057, 200+B (B = the block you just drew into).

4\. On the next frame, draw into the block that has just been freed (the former front).

The FPGA\'s write mask still automatically protects the current front block from CPU writes, in both modes.

**I/O port control (pseudo-block 8):** same as in AUTO mode, but with an extra bit (bit4 of the B value) to select MANUAL:

ld a,08h ; pseudo-block 8

ld b,32+16+5 ; bit5=enable, bit4=MANUAL mode, bits2:0=front block (here 5)

ld c,0e7h

out (c),a ; double buffer ON, MANUAL mode, front = block 5

See the complete machine-code example in EXAMPLES/DBUF/ (bouncing ball with real-time double-buffer toggling).

## WRX with the 8-16K RAM

Some WRX high-resolution programs place their graphics in the **8-16K** area (\$2000-\$3FFF) and point the I register there (for example, Psion\'s **Hi-res Chess**). On a real ZX81 this requires a RAM expansion in that region; on the SD81 Booster that region exists, but by default the interface treats it as a **RAM character generator** (the LOAD \*128C feature and games with user-defined characters), which needs exactly the opposite behaviour during the video refresh. Both are legitimate uses of the same region and cannot be told apart automatically, so it is selected with the command:

LOAD \*WRX : REM enable WRX mode in 8-16K

LOAD \*WRX STOP : REM disable (character generator mode, default)

(equivalent to POKE 2058,170 / POKE 2058,85, for machine-code use). Enable WRX mode **before loading** the program (for example LOAD \*WRX and then LOAD FAST \"HRCHESS\"). After a reset it returns to the default mode. It does not affect WRX programs that place their graphics at \$4000 or above, which always work without this command.

## 160x100 256-Colour Mode

POKE 2045,175 turns on a 160x100-pixel graphics mode with one byte per pixel: each byte is the index of a 256-entry palette, and the image is 16,000 bytes starting at the address set by POKE 2043/2044 (use blocks 0 to 6). Each row is output on two television lines. Each palette colour is four pulse densities from 0 to 15 (red, green, blue and brightness, at 208 MHz) that the resistor network of the video output turns into intermediate levels: more than 16 colours are visible at once. Any other value of POKE 2045 (170-174 or 85) turns the mode off.

- **Palette:** POKE 2063,n sets the pointer (0-255); POKE 2064,lo gives the low byte {G,B} of the colour; POKE 2065,hi gives the high byte {BRIGHT,R}: it writes the entry and the pointer advances. Before anything is loaded, the palette is RGB 3-3-2 without brightness.

- **Position:** POKE 2099,n (0-15) moves the image horizontally, in steps of one third of a pixel. The border comes from port \$7FEF, as in the Chroma81.

- **Sprites:** the 64 8x8 sprites (Appendix H), in both formats and with the extra sprites, in image pixels: X = column + 32 (32-191) and Y = row + 32 (32-131); each row of a sprite takes two television lines. Their colours come from the 16-colour palette, not from the 256-colour one.

- **Limits:** in this mode there is no fine scroll, scroll engine, blit or double buffer (there are sprites and the ring scroll, below). With the board\'s resistor network, the brightness is common to the three channels: a colour can only be reached if the difference between its highest and lowest channel does not exceed 0.455 V (a pure bright primary comes out somewhat washed out).

Example: EXAMPLES/MODE160 (256 colours at once: greys, primaries and a hue wheel; P and O move the image).

A complete game with this mode, the format B sprites and the ring scroll: ESTELA (13.7, sources in EXAMPLES/ESTELA).

![](media/image17.png){width="3.2in" height="2.4in"}

*The 160x100 256-colour mode (ESTELA, emulator)*

## 16-Colour Palette

The normal modes (text, HiRes, Spectrum, 70/80 columns, sprites and border) can use a 16-entry palette instead of the fixed Chroma81 colours. The index is the usual 4-bit colour, {BRIGHT,G,R,B}, the same as in the attributes and port \$7FEF; each entry has the same form as those of the 256-colour palette. It only applies with colour on (\$7FEF bit 5).

> POKE 2063,n : REM pointer (0-15)
>
> POKE 2064,lo : REM low byte {G,B}
>
> POKE 2066,hi : REM high byte {BRIGHT,R}: writes the entry and the pointer advances
>
> POKE 2067,1 : REM turns the palette on (POKE 2067,0 turns it off)

When off (after a reset), the default colours appear. Turning it on without loading anything changes nothing either: the entries start with the digital Chroma81 colours, and are kept when it is turned off. Example: EXAMPLES/COLORTEST (the P key steps through ramps of grey, red, green, blue, yellow, cyan and magenta, and the palette switched off).

## 160x200 16-Colour Mode, with Window, Sprites and Text

POKE 2045,176 turns on a 160x200-pixel grid (25 text rows of 8 lines) with 4 bits per pixel: 16 colours at once from the 16-colour palette, 80 bytes per row, and the high nibble is the pixel on the left. Each pixel lasts three 13 MHz cycles and each row is one television line.

- **Image window:** POKE 2070,first and POKE 2071,last+1 (in text rows, 0-25; by default 0 and 25, the 200 lines and 16,000 bytes). The image starts at HFILE and takes (last+1-first)\*640 bytes; outside the window the border colour appears and nothing is read. A 160x168 game, for example, uses first=1 and last+1=22.

- **Sprites:** the usual 64 8x8 sprites (Appendix H), with X = column + 32 (0-159) and Y = image row + 32. Their colours (both formats, Appendix H) come from the 16-colour palette.

- **40x25 text:** POKE 2069,1 (or 0) turns it on (off) and POKE 2068,paper\*16+ink sets the colours (by default ink 15 and paper 0). The cells are 4x8 image pixels (6x8 glyph) and lie over the image and the sprites. The codes (1,000 bytes, row\*40+column) go right after the image, at HFILE + 640\*(rows of the window) (with the ring scroll, after the ring); the glyphs come from the 256-character table. A code below 32 is a transparent cell; from 32 it is opaque, with ink and paper; bit 7 inverts the glyph.

- **Limits:** no fine scroll, engine or double buffer (there is the ring scroll, below); the 40x25 text does not exist in the 256-colour mode.

Examples: EXAMPLES/MODE160/mode160w.asm (window, sprites and text) and mode1604.asm (200 lines, nothing else); png2i4.py converts a 160x200 PNG of up to 16 colours into pic4.bin and pal4.bin.

## Ring Scroll of the 160-Pixel Modes

Both 160-pixel modes scroll in hardware vertically and horizontally, pixel by pixel, without copying the image: the FPGA only changes where it starts reading it. The image is a ring: what leaves the screen on one side comes back in on the opposite one.

> POKE 2072,r : REM image row shown at the top
>
> POKE 2073,n : REM rows of the ring (0 = the visible ones)
>
> POKE 2074,p : REM image pixel shown on the left
>
> POKE 2075,b : REM bytes per row of the ring (0 = 160 or 80)

- **Endless scroll of an image:** with 2073 and 2075 at 0, the ring is the image itself and changing 2072 and 2074 is enough: the background wraps around.

- **A world larger than the screen:** with a ring of more rows or columns than the visible ones (for example, 101 rows of 161 bytes in 160x100), the hidden ones are used to prepare what is about to come in: the program draws the new row or column there and then moves the scroll one pixel. Row r of the ring starts at HFILE + r\*(bytes per row), and the ring may exceed 16 KB. 2073 must be at least the number of visible rows (100, or those of the window in 160x200).

- **160x200:** 2074 counts in pixels, and an odd value shifts half a byte. The codes of the 40x25 text go after the ring, at HFILE + (rows of the ring)\*(bytes per row).

- **What does not move:** the 40x25 text, the sprites and the border.

- **When to write them:** they apply from the next line, so they are best changed when the frame starts (VSYNC), like the sprites. Reset sets them to 0: no scroll.

Examples: EXAMPLES/SCRL160 (a world of tiles that moves with Q, A, O and P in both modes; M changes mode) and EXAMPLES/SPRXTRA (the background, a photo, moves with O, P, Q and A under the sprites).

## Image Viewers: PHOTO, IMGVIEW, BMP and JPG Files

The images of the 160x100 256-colour mode are stored in .I16 files: the I160 mark, 512 bytes of palette (the 256 entries of 2 bytes) and the 16,000 pixels. There are two viewers: PHOTO (EXAMPLES/PHOTO) shows the IMGnnn.I16 files in its folder (N next, B previous, SPACE quits) and IMGVIEW is the one the explorer launches (Appendix J) when you open a .BMP, a .JPG or an .I16.

A .BMP is opened directly: the microcontroller converts it when it opens it (area-average scaling to 160x100 and a reduction to 256 colours by median cut; it takes a few seconds depending on the size) and offers it as an .I16. Uncompressed BMP files of 1, 4, 8, 24 and 32 bits are accepted. The F key changes how the image is placed: keeping its proportions (with black bands; the starting one), cropped (fills the screen without distortion) or stretched.

JPG files (.JPG or .JPEG) open the same way, with the same placements: sequential (baseline) 8-bit JPG files are accepted, greyscale or colour, with any usual colour subsampling, and the EXIF orientation of phone photos is respected. Progressive JPG files open with their first pass only, so they come out blurrier. Arithmetic-coded and CMYK JPG files are not accepted; the reason is left in the same /MAN/BMPERR.TXT. PHOTO also shows IMGnnn.JPG files, and to convert a JPG to .I16 on the PC there is jpg2i16.py (EXAMPLES/PHOTO).

If the BMP cannot be converted, the reason is left in /MAN/BMPERR.TXT (LOAD THEN PRINT \"\*BMPERR\"): NOT A BMP FILE, BAD BMP HEADER, UNSUPPORTED BMP DEPTH, UNSUPPORTED BMP (COMPRESSED), BMP TOO LARGE, BMP TRUNCATED or OUT OF MEMORY. To convert a PNG to .I16 there is png2i16.py (EXAMPLES/PHOTO). Programs open it with MCU command 76 (15.5).

## Control POKEs summary

| **Address** | **Value** | **Function** |
|-----------|-----------------|--------------------------------------------|
| 2040 | 1 / 0 | Enable / disable simulated interrupts |
| 2043 | \<low\> | Low byte of screen file address |
| 2044 | \<hi\> | High byte of screen file address |
| 2045 | 170 | Activate Superfast text mode |
| 2045 | 171 | Activate Superfast native HiRes |
| 2045 | 172 | Activate Superfast Spectrum HiRes |
| 2045 | 173 | Turn on Superfast 70-column text |
| 2045 | 174 | Turn on Superfast 80-column text |
| 2045 | 175 | Turn on the 160x100 256-colour graphics mode |
| 2045 | 176 | Turn on the 160x200 16-colour graphics mode (4 bpp) |
| 2045 | 85 | Deactivate Superfast |
| 2046 | \<attr\> | Change border attributes |
| 2047 | 170 | Activate border pattern |
| 2047 | 85 | Deactivate border pattern |
| 2048--2055 | \<data\> | Define border pattern (8 bytes) |
| 2056 | xxxx | Disable control pokes and enable writing to block 0 |
| 2057 | 168+B | Enable double buffer (front buffer = block B, 0-7) |
| 2057 | 200+B | Enable double buffer, MANUAL mode (front buffer = block B, 0-7) |
| 2057 | 85 | Disable double buffer |
| 2058 | 170 | Enable WRX in the 8-16K RAM |
| 2058 | 85 | Disable WRX (character generator mode) |
| 2090 | 0-7 | Fine horizontal scroll, Superfast (0-7 pixels) |
| 2091 | \<map\> | Rows 0-7 with fine scroll active (bit0=row 0) |
| 2092 | \<map\> | Rows 8-15 with fine scroll active |
| 2093 | \<map\> | Rows 16-23 with fine scroll active |
| 2094 | 0-15 | 70/80-column calibration: horizontal shift, in characters |
| 2095 | 0-15 | 70/80-column calibration: trims the width (80 minus n characters) |
| 2096 | \<addr_low\> | Low byte of the alternative screen address (Superfast) |
| 2097 | \<addr_high\> | High byte of the alternative screen address |
| 2098 | 170 / 85 | Enable / disable the alternative screen address |
| 2059 | \<base_low\> | Low byte of the alternative attribute table (Chroma mode 1) |
| 2060 | \<base_high\> | High byte of the alternative attribute table |
| 2061 | 170 / 85 | Enable / disable the alternative attribute table |
| 2062 | 170 / 85 | Extend MC45 to blocks 6 and 7 as well / back to 4 and 5 only |
| 2063 | \<n\> | Palette pointer (256 colours: 0-255; 16-colour palette: 0-15) |
| 2064 | \<low\> | Low byte {G,B} of the colour about to be written |
| 2065 | \<high\> | High byte {BRIGHT,R}: writes the 256-colour palette entry and the pointer advances |
| 2066 | \<high\> | Same, but writes the 16-colour palette entry |
| 2067 | 1 / 0 | Turn the 16-colour palette on / off |
| 2068 | \<paper\*16+ink\> | 40x25 text colours (160x200 mode), 16-colour palette indices |
| 2069 | 1 / 0 | Turn the 40x25 text on / off (160x200 mode) |
| 2070 | \<first\> | First text row of the image window (160x200 mode, 0-25) |
| 2071 | \<last+1\> | Text row after the last one of the window (160x200 mode, 0-25) |
| 2072 | \<row\> | Scroll of the 160-pixel modes: image row shown at the top |
| 2073 | \<rows\> | Rows of the scroll ring (0 = the visible ones) |
| 2074 | \<pixel\> | Image pixel shown on the left (160x200: odd = half a byte) |
| 2075 | \<bytes\> | Bytes per row of the ring (0 = 160 in 160x100, 80 in 160x200) |
| 2099 | 0-15 | Horizontal position of the 160x100 mode, in steps of one third of a pixel (default 8) |

With LOAD \*ROMLOCK active, writes to every address in this table and to the sprite registers (2100-2131, Appendix H) have no effect (except 2040), as with a real ROM. LOAD \*ROMLOCK STOP enables them again (see 7.5).

# Appendix G --- Audio Technical Reference: AY chip, VGM and allophones

## AY-3-8910/12 Chip Registers

The SD81 Booster AY emulator is register-level compatible with the original chip. It supports three independent voices, envelope and noise.

| **Reg** | **Description** | **B7** | **B6** | **B5** | **B4** | **B3** | **B2** | **B1** | **B0** |
|-----|---------------------|:--:|:--:|:-----:|:-----:|:-----:|:-----:|:-----:|:-----:|
| **R0** | Channel A --- tone period (low) | B7 | B6 | B5 | B4 | B3 | B2 | B1 | B0 |
| **R1** | Channel A --- tone period (high) | --- | --- | --- | --- | B3 | B2 | B1 | B0 |
| **R2** | Channel B --- tone period (low) | B7 | B6 | B5 | B4 | B3 | B2 | B1 | B0 |
| **R3** | Channel B --- tone period (high) | --- | --- | --- | --- | B3 | B2 | B1 | B0 |
| **R4** | Channel C --- tone period (low) | B7 | B6 | B5 | B4 | B3 | B2 | B1 | B0 |
| **R5** | Channel C --- tone period (high) | --- | --- | --- | --- | B3 | B2 | B1 | B0 |
| **R6** | Noise period | --- | --- | --- | B4 | B3 | B2 | B1 | B0 |
| **R7** | Channel enable | --- | --- | Noise C | Noise B | Noise A | Tone C | Tone B | Tone A |
| **R8** | Channel A amplitude | --- | --- | --- | Env. | L3 | L2 | L1 | L0 |
| **R9** | Channel B amplitude | --- | --- | --- | Env. | L3 | L2 | L1 | L0 |
| **R10** | Channel C amplitude | --- | --- | --- | Env. | L3 | L2 | L1 | L0 |
| **R11** | Envelope period (low) | B7 | B6 | B5 | B4 | B3 | B2 | B1 | B0 |
| **R12** | Envelope period (high) | B7 | B6 | B5 | B4 | B3 | B2 | B1 | B0 |
| **R13** | Envelope shape | --- | --- | --- | --- | --- | B2 | B1 | B0 |

| **ℹ** | *In R7, a bit at 0 enables the channel; at 1 it disables it. In R8--R10, if the Env. bit is active, amplitude is controlled by the envelope (R11--R13) instead of L3--L0.* |
|------|------------------------------------------------------------------|

## I/O Ports --- Two ZonX-81 Compatible AY Chips

The SD81 Booster implements two physical AY chips, compatible with the standard ZonX-81 interface, using partial address decoding: only bits A1, A2, A3, A5 and A7 are checked; bits A0, A4 and A6 are don\'t-care.

| **Chip** | **Register select (latch)** | **Data write** |
|--------------------------------|---------------------|------------|
| Chip A (standard ZonX-81, A3=1) | \$CFh / \$DFh | \$0Fh / \$1Fh |
| Chip B (SD81 Booster extension, A3=0) | \$C6h | \$06h |

Bit A7 acts as the AY\'s BC1 line: during a write, A7=1 selects the register (address latch) and A7=0 writes the data into the already-selected register. PSG status read-back (BC1=1, BDIR=0) is implemented in the FPGA but not currently exposed via firmware/BASIC.

## VGM Player Opcodes

The interface VGM player only interprets opcodes referring to the AY chip. The rest are ignored without producing an error.

| **Opcode** | **Parameters** | **Description** |
|---------|------------|---------------------------------------------------|
| **61h** | nn nn | Wait n samples (little-endian, 0--65535; ≈ 1.49 s maximum). Long pauses are represented with several consecutive commands. |
| **62h** | --- | Wait 735 samples (1/60 of a second). Equivalent to 61h DFh 02h. |
| **63h** | --- | Wait 882 samples (1/50 of a second). Equivalent to 61h 72h 03h. |
| **A0h** | aa dd | Write value dd to AY register number aa. |

## SP0256-AL2 Allophone Table

These are the allophones the interface builds speech from. LOAD \*SAY \"text\" converts the text into them, so there is no need to know the codes.

| **Code** | **Allophone** | **Example** | **Code** | **Allophone** | **Example** |
|--------|-------------|-----------------|--------|-------------|----------------|
| **\$00** | PA1 | pause 10 ms | **\$20** | AW | out |
| **\$01** | PA2 | pause 30 ms | **\$21** | DD2 | do |
| **\$02** | PA3 | pause 50 ms | **\$22** | GG3 | wig |
| **\$03** | PA4 | pause 100 ms | **\$23** | VV | vest |
| **\$04** | PA5 | pause 200 ms | **\$24** | GG1 | got |
| **\$05** | OY | boy | **\$25** | SH | ship |
| **\$06** | AY | sky | **\$26** | ZH | azure |
| **\$07** | EH | end | **\$27** | RR2 | brain |
| **\$08** | KK3 | comb | **\$28** | FF | food |
| **\$09** | PP | pow | **\$29** | KK2 | sky |
| **\$0A** | JH | dodge | **\$2A** | KK1 | can\'t |
| **\$0B** | NN1 | thin | **\$2B** | ZZ | zoo |
| **\$0C** | IH | sit | **\$2C** | NG | anchor |
| **\$0D** | TT2 | to | **\$2D** | LL | lake |
| **\$0E** | RR1 | rural | **\$2E** | WW | wool |
| **\$0F** | AX | succeed | **\$2F** | XR | repair |
| **\$10** | MM | milk | **\$30** | WH | whig |
| **\$11** | TT1 | part | **\$31** | YY1 | yes (short) |
| **\$12** | DH1 | they | **\$32** | CH | church |
| **\$13** | IY | see | **\$33** | ER1 | fir (short) |
| **\$14** | EY | beige | **\$34** | ER2 | fir (long) |
| **\$15** | DD1 | could | **\$35** | OW | beau |
| **\$16** | UW1 | too | **\$36** | DH2 | they |
| **\$17** | AO | aught | **\$37** | SS | vest |
| **\$18** | AA | hot | **\$38** | NN2 | no |
| **\$19** | YY2 | yes (long) | **\$39** | HH2 | hoe |
| **\$1A** | AE | hat | **\$3A** | OR | store |
| **\$1B** | HH1 | he | **\$3B** | AR | alarm |
| **\$1C** | BB1 | business (short) | **\$3C** | YR | clear |
| **\$1D** | TH | thin | **\$3D** | GG2 | guest |
| **\$1E** | UH | book | **\$3E** | EL | saddle |
| **\$1F** | UW2 | food | **\$3F** | BB2 | business (long) |

# Appendix H --- Hardware sprites

The SD81 Booster includes a sprite system handled entirely by hardware: 64 sprites of 8×8 pixels, each with its own transparency mask and its own colour per row (several colours within the same sprite), automatically composited over the background image at no CPU cost. They are controlled with POKEs to a fixed address block, or more conveniently with six dedicated LOAD \* commands. Each sprite uses the classic format (A: one bit per pixel and two colours per row) or the 4-bits-per-pixel one (B: up to 16 colours per row, with the graphic in a sheet in memory), and up to 127 extra sprites can be added to the 64.

## Coordinate system

A sprite\'s position is expressed in a coordinate system offset by 32 pixels from the screen, so a sprite can enter and leave through any edge with a clean clip instead of abruptly reappearing on the opposite side:

sprite coordinate 32 = screen pixel 0

X: 0-318 (32 off-screen left, 256 visible, 32 off-screen right)

Y: 0-255 (32 off-screen above, 192 visible, 32 off-screen below)

Any sprite pixel that falls outside the real visible screen area (0,0)-(255,191) simply isn\'t drawn. That\'s why X needs 9 bits (two POKEs: low byte and high byte) while Y fits in a single byte.

## Sprites in 70 and 80 columns

Sprites (the 64 normal ones and the extras, in formats A and B) also work in the 70- and 80-column modes (LOAD \*COL70 and LOAD \*COL80). Each sprite pixel takes up two pixels of the text, as in 32 columns, and the visible area is 280 sprite pixels wide: X goes from 32 to 311 (column 0 is 32; LOAD \*SPRITE accepts up to 318). Y is the usual one (32 to 223, 192 lines). A sprite that goes off the sides is clipped. The width follows POKE 2095 (clipping) and the origin follows POKE 2094 (offset). The 160-pixel modes do not change. Example: EXAMPLES/SPR80.

## Address map (POKE 2100-2131)

Just like HFILE or the border pattern, these addresses fall within the first 8 KB of the Z80 memory map (ROM area): the interface intercepts these specific writes instead of letting them fall through, so no real memory is needed there. Before writing a sprite\'s colour, pixel data or mask, it must be selected first with POKE 2100,n.

| **Address** | **Value** | **Function** |
|-----------|--------|-----------------------------------------------------|
| 2100 | 0-63 | Selects the active sprite. Subsequent writes affect this sprite. |
| 2101 | 0/1 | Enables (1) or disables (0) the selected sprite. |
| 2102 | 0-255 | X coordinate, low 8 bits. |
| 2103 | byte | Bit 0: X coordinate, bit 8 (full range 0-318). Bits 4-7: transparent colour of format B (by default 0). |
| 2104 | 0-255 | Y coordinate (32 = first visible line). |
| 2105-2112 | byte | Colour of each of the 8 rows: ink×16+paper (0-15 each). Format A only. |
| 2113-2120 | byte | Pixel pattern of each of the 8 rows. Format A only. |
| 2121-2128 | byte | Mask of each of the 8 rows, in both formats (bit at 1 = visible). |
| 2129 | 0-7 | 8 KB block of the format B graphic sheets (by default 2). Applies when the next frame starts. |
| 2130 | 0-255 | Page of the selected sprite: 0 = format A; any other = format B, with the graphic in cell \<page\> of the sheet. |
| 2131 | 0-127 | Number of extra sprites (0 = none). Reset sets it to 0. |

## How each pixel is drawn

Three bits combine for each sprite pixel, one from each array at the same row and column:

**1. Mask ---** if the bit is 0, that point is transparent and whatever is underneath shows through (background, text, another lower-priority sprite). If it\'s 1, the sprite draws something there.

**2. Pixel data ---** only matters if the mask is 1: bit=1 uses that row\'s ink colour, bit=0 uses that row\'s paper colour.

Since colour is defined row by row (not a single colour per sprite), one sprite can mix several colours --- for example, a ball with different coloured bands on each line.

## Colour format

Each row\'s colour byte is ink×16+paper, with ink and paper each on the 0-15 scale (the same one used by LOAD \*COLOR and LOAD \*BORDER): bit 3 = bright, bit 2 = green, bit 1 = red, bit 0 = blue. This format is the same in both CHROMA and SPECTRUM mode --- the sprite\'s colour is applied after the hardware has already resolved which of the two modes is active, so there\'s no need to worry about the mode when defining a sprite\'s colour.

## Format B: 4 bits per pixel with a graphic sheet

With a page other than 0 (POKE 2130), the sprite does not use its colour and pixel rows: its graphic is a 32-byte cell of the sheet, 8 rows of 4 bytes, and the high nibble of each byte is the pixel on the left. Each pixel is directly its 4-bit colour, in the same format as the rows of format A (or the entry of the 16-colour palette, if it is active), so one row can carry all 16 colours.

The sheet is the 8 KB block chosen by POKE 2129 (0-7, by default 2), and the cell of page p starts at block\*8192 + p\*32. The sheets are read from the copy of the memory kept by the FPGA, which updates itself with everything the Z80 writes: it is enough to write the graphics as normal RAM (or with LOAD \*HEX). Blocks 0 and 1 hold the sprite tables, so the sheets go in 2 to 7.

A pixel shows if its mask bit (POKE 2121-2128) is 1 and it is not the sprite\'s transparent colour, held in bits 4-7 of POKE 2103 (by default 0; with another transparent colour, 0 is just another colour). The mask and the transparent colour belong to each sprite, so several sprites can share a cell with a different clipping. A format B sprite with its mask at 0 does not show, and LOAD \*SPRITE writes the whole of POKE 2103, so it sets the transparent colour back to 0.

To animate a sprite, just change its page. Changing the block of POKE 2129 changes the sheet of all of them at once, when the next frame starts.

A program that uses format B must leave its sprites on page 0 when it exits: the ROM only clears them at start-up, and alternative ROMs not even that.

## Extra sprites

POKE 2131,M adds M more sprites (0-127) to the 64 normal ones, in both formats. They are not in the POKE 2100 tables: the entry of extra j is the 32 bytes of page j of the sheet (block\*8192 + j\*32), with the same fields as a normal sprite, and the program writes them as RAM:

> +1 X (bits 0-7) +2 bit 0: X bit 8; bits 4-7: transparent +3 Y
>
> +4..+11 colour of each row (A) +12..+19 pixel (A)
>
> +20..+27 mask +29 page (0 = format A)

They have no enable bit: an extra with Y = 0 does not show. A format B extra cannot use its own page as its cell. They have lower priority than the 64 normal ones and, among themselves, the lowest number wins. POKE 2131 goes back to 0 on reset.

## Priority between overlapping sprites

If more than one sprite is active at the same pixel, the highest-numbered one wins (sprite 63 covers sprite 0). There is no other drawing-order control besides the sprite number. The extra sprites stay below all the normal ones, and among them the lowest number wins.

## BASIC commands

**LOAD \*SPRITE \<n\>,\<x\>,\<y\>** --- selects sprite \<n\> (0-63), sets its position and enables it, in a single step.

LOAD \*SPRITE 0,150,88

**LOAD \*SPRITE \<n\> STOP** --- hides sprite \<n\> without touching its position or graphic data.

LOAD \*SPRITE 0 STOP

**LOAD \*SPRCOL / LOAD \*SPRPIX / LOAD \*SPRMASK \<n\>,\"\<16 hex chars\>\"** --- load, respectively, the colour, pixel data or mask of sprite \<n\>: 16 hexadecimal characters = 8 bytes = one row per byte. Each command automatically selects the given sprite.

LOAD \*SPRCOL 0,\"0202020606060606\"

LOAD \*SPRPIX 0,\"070810182626181C\"

LOAD \*SPRMASK 0,\"070F1F1F3F3F1F1F\"

16 hex characters are used instead of a single 48-character block (colour+pixel+mask together) precisely to reduce the risk of a mistake when typing such a long string by hand.

**LOAD \*SPRPAGE \<n\>,\<page\>** --- sets the page of sprite \<n\> (POKE 2130): 0 = format A, any other = format B with the graphic in that cell of the sheet.

LOAD \*SPRPAGE 0,224

**LOAD \*SPRBASE \<b\>** --- chooses the 8 KB block of the format B sheets (POKE 2129, 0-7).

LOAD \*SPRBASE 3

## Capacity

The current firmware supports 64 sprites, with free per-pixel positioning and colour per row, but at most 12 of them can appear on the same screen line. If more than 12 active sprites cross the same line, the 12 with the highest index are drawn on that line and the others do not appear; on the lines where they do not coincide they show normally. It is a limit similar to the NES\'s (which had 8 per line), and programs that move many sprites together usually rotate which ones are left out in each frame so that they flicker instead of disappearing. Any active sprite that crosses the line counts, wherever it is horizontally, and an active sprite off the screen also takes a slot: it is best to disable it (LOAD \*SPRITE n STOP). A change to a sprite\'s data shows from the next line. It is a fixed figure for the end user \-\--it depends on the specific FPGA bitstream installed in the interface\-\--, not something configurable from BASIC.

Besides the limit of 12, the hardware has a fixed time on each line to prepare the sprites: looking at each sprite costs a little even if it is not on that line, and loading a format B one costs somewhat more than a format A one. With the 64 normal sprites the 12 always fit; each extra sprite takes time away on every line. With 64 extras, 5 format B sprites per line (or 6-7 A) are guaranteed; if they do not fit, the lowest-priority ones are lost on that line, that is, the highest-numbered extras. It is best to give the low extra numbers to whatever must not disappear and use the high ones for loose things.

Scrabble (9.9) uses three sprites (the cursor and two arrows) and makes the cursor blink by changing its mask to 0, so it erases no background dot while it is off.

ESTELA (13.7) uses a sheet of 128 format B cells in block 3, 64 sprites and the 16-colour palette.

Examples: EXAMPLES/SPRDBUF (both formats on the same line, mask, transparent colour, the limit of 12 per line and three extra sprites) and EXAMPLES/SPRXTRA (an animated 15-colour rainbow in format B, 64 normal sprites and up to 64 extras in the 160x100 mode, with the time limit in view).

# Appendix I --- CP/M: an alternative operating system

Besides the ZX81\'s built-in BASIC, the SD81 Booster can boot CP/M, the standard operating system of professional 8-bit microcomputers from the late 70s and 80s. Two ports exist for this hardware:

**CP/M 2.2,** the classic version, with no memory banking: up to about 41 KB of TPA (transient program area) in MC45 mode.

**Banked CP/M 3 (CP/M Plus),** which uses the SD81 Booster\'s memory paginator to split RAM into independent 8 KB system and user banks. This is the one documented in this appendix.

CP/M 3 adds, over 2.2: more TPA (the system and the user no longer share the same bank), a RAM disk, the real-time clock integrated into file timestamps, a 256-character colour console, and a network driver for BBS and WiFi communication systems.

The system follows the Digital Research (DRI) standard as far as the hardware allows: same CCP, BDOS and BIOS format, same .COM program conventions, same public BIOS call table. What\'s specific to this port is the memory paging layer (the XIOS) and the device drivers --- disk, keyboard, console, clock and network --- written for the SD81 Booster hardware.

## CP/M 2.2: the two build modes

CP/M 2.2 is distributed in two variants, selected at build time, depending on whether MC45 mode is used (see chapter 11, "Memory management", and in particular "Extending MC45 to blocks 6 and 7"):

| **Mode** | **MC45** | **TPA** | **Video RAM** | **Recommended for**             |
|---------------|---------------|---------------|---------------|---------------|
| 32 KB    | No       | \~24 KB | \$8000        | General CP/M use                |
| 48 KB    | Yes      | \~41 KB | \$C000        | Turbo Pascal and large programs |

The 32 KB mode works on any SD81 Booster with nothing special to enable. The 48 KB one needs MC45 turned on, and gives almost double the TPA --- the difference between being able to compile with Turbo Pascal or not.

CP/M 3 needs ALL memory above 32 KB for its bank paging, not just blocks 4 and 5 --- hence it uses the MC45 extension to blocks 6 and 7 described in chapter 11 (POKE 2062,170). CP/M 3\'s own boot process turns it on by itself, with nothing for the user to do.

## Installation and boot

The system is distributed as a single file, SYSTEM.BIN, containing the BIOS, BDOS and CCP already linked together. It loads from BASIC just like any other machine code block and starts with USR:

> LOAD FAST \"SYSTEM.BIN\" CODE 24576
>
> RAND USR 24576

Besides SYSTEM.BIN, the card needs the disk images: A.IMG through D.IMG (2 MB each, with 256 directory entries) at the root of the SD card. CP/M 3 images use their own format and are NOT compatible with CP/M 2.2\'s or BASIC\'s --- they can\'t be mixed. A fifth drive, E:, is a RAM disk that needs no image: it\'s created empty on every boot and its contents are lost on power off or reset.

## Banked memory

The SD81 Booster pages memory into 8 blocks of 8 KB. CP/M 3 uses that capacity to keep two complete contexts: a system one (where the BIOS and BDOS live) and a user one (the TPA, where programs run). The topmost block (\$E000-\$FFFF) is common to both contexts --- that\'s where everything that needs to be reachable no matter which one is active lives, including the public BIOS call table (see below).

A user program doesn\'t need to know any of this: the system itself handles the context switch on every BDOS or BIOS call. It only matters if you\'re writing code that accesses memory outside the TPA, or that needs to be faster than a normal BDOS call (see "Calling the BIOS directly").

## Disks: A: to D: (SD card) and E: (RAM)

A: to D: are the four drives backed by the SD card, in standard CP/M 3 format (2 KB allocation block, 256 directory entries). E: is a RAM disk of about 390 KB, fast but volatile --- useful for compiles, temporary files, or anything that doesn\'t need to survive a reset.

MOUNT3.COM lets you hot-swap the image mounted on a drive without restarting the system --- needed to swap virtual floppies during a long session.

## Keyboard

The ZX81 doesn\'t have a full ASCII keyboard: it\'s missing symbols, and only has one arrow key per SHIFT combination. The table below summarises how each character is reached. See "CP/M keyboard table" for the full list.

**Direct and SHIFT+key:** letters, digits and the arrows (WordStar-style: SHIFT+5/6/7/8 = left/down/up/right).

**ENTER+key:** the symbols the ZX81 doesn\'t have printed directly --- including the ones needed to program in C or use a BBS (@ \\ \| \~ \` \_ \# % & !, among others).

**SHIFT+ENTER, then a key:** control mode. Gives \^A-\^Z with letters, and NUL with the space bar.

**SHIFT+9 and SHIFT+0:** backspace (BS, \$08) and delete (DEL, \$7F) --- both, because different remote software expects a different byte for the same function.

**SHIFT+.:** tab (TAB, \$09).

## Real-time clock

CP/M 3 stamps the creation/modification date and time of every file using the board\'s RTC. The clock is set through the SD81 Booster\'s own RTC (for example from BASIC, or by syncing it via NTP if a WiFi module is fitted) --- CP/M only reads whatever the RTC already has.

## Console: 256-character colour terminal

The local console understands a subset of ANSI/VT100 sequences, enough for BBS, full-screen editors and any program that draws in colour:

**Cursor movement:** ESC\[row;colH (or f), ESC\[nA/B/C/D (up/down/right/left), ESC\[s/ESC\[u (save/restore position).

**Clearing:** ESC\[2J (screen), ESC\[K (end of line).

**Colour:** ESC\[\...m (SGR) --- see the SGR utility below for the list of supported codes.

**ESC\[6n (cursor position request):** actually answered, with ESC\[row;colR --- needed because some programs (BBS included) measure the terminal size this way before starting.

256 characters (full CP437 set, not just printable ASCII).

## Calling the BIOS directly

Every BIOS function is reachable from a user program without going through the BDOS, via a public jump table of 3 bytes each, starting at address \$FF00:

| **Function** | **Index** | **Address** |
|--------------|-----------|-------------|
| CONST        | 2         | \$FF06      |
| CONIN        | 3         | \$FF09      |
| CONOUT       | 4         | \$FF0C      |
| AUXOUT       | 6         | \$FF12      |
| AUXIN        | 7         | \$FF15      |
| AUXIST       | 18        | \$FF36      |
| AUXOST       | 19        | \$FF39      |

(address = \$FF00 + index × 3; the full list of 33 entries follows the standard CP/M 3 order).

It\'s the same technique WordStar and Turbo Pascal use to avoid paying the BDOS cost on frequent console operations, and it\'s meant for programs that need the best performance possible --- for example, a communications terminal. The TERM program included with the system (see below) is a real example: it calls CONOUT this way, and that multiplies console speed several times over going through the BDOS.

## Communications

The system includes a network driver (NET) that exposes a raw byte stream to the Z80, as if it had a modem attached --- the software itself decides what to do with that stream (for example, sending AT commands to dial a connection). The real WiFi bridge is handled by the board\'s ESP32 module; the Z80 knows nothing about sockets or addresses.

TERM.COM is the terminal included to use NET. Unlike a typical CP/M program, it does NOT go through the AUX: logical device or the BDOS: it talks to the network hardware directly, with the same direct BIOS call trick described above for screen output. The reason is performance --- a generic terminal honouring DEVICE AUX: would be several times slower --- and it means TERM is built specifically for NET, not as a substitute for a general-purpose communications terminal.

TERM keys (all with ENTER+key):

| **Key**     | **Function**                             |
|-------------|------------------------------------------|
| **ENTER+0** | Exit                                     |
| **ENTER+9** | Toggle local echo (see it as you type)   |
| **ENTER+8** | Toggle file logging (with TERM file.BIN) |

Before a connection is open, whatever the Z80 writes over NET is interpreted as Hayes modem (AT) commands. Once connected, everything written goes straight to the socket --- AT commands included, unless command mode is re-entered with "+++". Supported commands:

| Command | Effect |
|------------------------------------|------------------------------------|
| AT | Check. Replies OK. |
| ATDT host:port | Opens the socket (a space after "DT" is optional). Replies CONNECT or NO CARRIER. |
| ATDL | Redials the last host:port dialed, whether it succeeded or not. ERROR if nothing was ever dialed. |
| ATH / ATH0 | Hangs up. Replies OK. |
| ATO / ATO0 | Returns to data mode without hanging up. Replies CONNECT. |
| ATE0 | Turns off command echo in command mode. |
| ATE1 | Turns on command echo (the default). |
| ATZ | Resets to the initial state: hangs up and restores echo. Replies OK. |
| +++ | Escapes to command mode without hanging up, with a one-second silence before and after. Replies OK. |

Responses always end in CR/LF: OK, CONNECT, NO CARRIER, ERROR. If the other end closes the connection, TERM gets NO CARRIER and switches back to command mode on its own --- there is no automatic reconnection of the session: to dial again, use ATDT or ATDL, just like on a real modem.

There is also a configuration web page (http://\<wifi-module-ip\>/telnet) that lets you set the destination and check connection status without AT commands --- mainly meant for testing. The path real software uses is ATDT/ATDL.

## Included utilities

| **Program**    | **Function**                            |
|----------------|-----------------------------------------|
| **MOUNT3.COM** | Hot-swaps the image mounted on a drive  |
| **TERM.COM**   | Communications terminal (see above)     |
| **CLS.COM**    | Clears the screen and homes the cursor  |
| **SGR.COM**    | Changes the console\'s ink/paper colour |
| **BORDER.COM** | Changes the border colour               |

SGR parameters sends the ANSI sequence ESC\[parameters m to the console, separated by ;:

| **Code** | **Effect** |
|------------------------------------|------------------------------------|
| **0** | Restore default colours |
| **1** | Bright ink |
| **30-37** | Ink colour: black, red, green, yellow, blue, magenta, cyan, white |
| **40-47** | Paper colour, same colour table |

> SGR 0 reset
>
> SGR 33 yellow ink
>
> SGR 1;33;44 bright yellow ink, blue paper

BORDER n, with n from 0 to 7 (normal colour) or 8 to 15 (same colour, bright, by adding 8) --- see Appendix E, "Chroma81 interface port (7FEFh)", "Writing" section, for the full port format.

> BORDER 4 blue border
>
> BORDER 12 bright blue border

## CP/M keyboard table

![](media/image18.png){width="5.5in" height="2.4287128171478565in"}

ENTER+8 and ENTER+9 are labelled by their function (LOG, ECO) rather than by the control code they send (\$1E, \$1C): they\'re the ones TERM uses for its own menu.

| **Key**   | **Direct** | **SHIFT** | **ENTER** |
|-----------|------------|-----------|-----------|
| **1**     | 1          | ESC       | !         |
| **2**     | 2          | ---       | @         |
| **3**     | 3          | ---       | \#        |
| **4**     | 4          | ---       | \|        |
| **5**     | 5          | ←         | \%        |
| **6**     | 6          | ↓         | &         |
| **7**     | 7          | ↑         | ---       |
| **8**     | 8          | →         | ---       |
| **9**     | 9          | BS        | \^\\      |
| **0**     | 0          | DEL       | \^\]      |
| **Q**     | q          | Q         | \'        |
| **W**     | w          | W         | {         |
| **E**     | e          | E         | }         |
| **R**     | r          | R         | \[        |
| **T**     | t          | T         | \_        |
| **Y**     | y          | Y         | \]        |
| **U**     | u          | U         | \$        |
| **I**     | i          | I         | (         |
| **O**     | o          | O         | )         |
| **P**     | p          | P         | \"        |
| **A**     | a          | A         | ---       |
| **S**     | s          | S         | \\        |
| **D**     | d          | D         | ---       |
| **F**     | f          | F         | \~        |
| **G**     | g          | G         | \`        |
| **H**     | h          | H         | \^        |
| **J**     | j          | J         | \-        |
| **K**     | k          | K         | \+        |
| **L**     | l          | L         | =         |
| **Z**     | z          | Z         | :         |
| **X**     | x          | X         | ;         |
| **C**     | c          | C         | ?         |
| **V**     | v          | V         | /         |
| **B**     | b          | B         | \*        |
| **N**     | n          | N         | \<        |
| **M**     | m          | M         | \>        |
| **.**     | .          | TAB       | ,         |
| **SPACE** | space      | space     | space     |
| **ENTER** | CR         | CR        | CR        |

Also, SHIFT+ENTER then a letter gives \^A-\^Z (letter AND \$1F), and SHIFT+ENTER+space gives NUL.

## CP/M 3 memory map (summary)

| **Range** | **Contents** |
|------------------------------------|------------------------------------|
| **\$0000-\$DFFF** | Banked: TPA (user context) or BIOS/BDOS/CCP (system context), depending on which is active |
| **\$E000-\$FFFF** | Common to both contexts: the SCB (\$FE00), the public BIOS call table (\$FF00), and the rest of the state that must look the same from both sides |

The exact TPA size depends on the final system configuration; it can be checked by booting and looking at CP/M 3\'s startup message (Banked memory, NN.NK TPA).

## CP/M and the debugger

The hardware debugger (Appendix L) works with CP/M. Press the QuickSilva button for 1 to 3 seconds and its screen appears; S, O, U and C step or carry on, and pressing the button again also carries on. With CP/M, block 0 (\$0000-\$1FFF) is CP/M\'s RAM, so the sprites and the control POKEs, which live in that block, do not exist while CP/M is running. While the debugger is on screen, block 0 behaves again like the usual ROM and CP/M\'s RAM is left alone: when you carry on, everything is as it was.

Snapshots work too: the QuickSilva button for more than 3 seconds (or snap in the console) saves the CP/M state and LOAD \*Z81 restores it. The history (th) keeps noting the instructions even though block 0 is RAM.

# Appendix J --- The file explorer

The explorer (EXPLORER.BIN) is an SD card browser in Superfast 70-column text mode, with one colour per character, meant to save having to remember file names or LOAD commands to load a program, view an image, or manage the card.

## Boot

> 2 LET ORG=24576
>
> 3 LOAD FAST
>
> 5 LET A\$=\"7658\<\"
>
> 6 LOAD \*JOY A\$
>
> 10 FAST
>
> 12 LOAD \*FULLPAG
>
> 15 LOAD THEN CLEAR ORG-1
>
> 20 LOAD FAST \"/EXPLORER/EXPLORER.BIN\" CODE ORG
>
> 30 LET N=USR ORG
>
> 32 LET E=N\>255
>
> 34 IF E THEN LET N=N-256
>
> 40 IF N=0 THEN GOTO 5000
>
> 50 LET F\$=\"\"
>
> 55 LET EXT = 255
>
> 60 FOR I=0 TO N-1
>
> 65 LET A\$=CHR\$ (PEEK (ORG+3+I))
>
> 67 IF A\$=\".\" THEN LET EXT = I+1
>
> 70 LET F\$=F\$+A\$
>
> 80 NEXT I
>
> 83 IF E THEN GOTO 2000
>
> 85 SLOW
>
> 90 LET E\$=F\$(EXT TO )
>
> 92 IF (E\$ = \".BMP\") OR (E\$ = \".I16\") OR (E\$=\".JPG\") OR (E\$=\".JPEG\") THEN GOTO 3000
>
> 95 LOAD THEN CLEAR 32767
>
> 100 IF (E\$ = \".P\") OR (E\$=\".B81\") OR (E\$=\".81\") OR (E\$=\".WAV\") OR (E\$=\".ROM\") THEN LOAD FAST F\$ THEN GOTO 1
>
> 110 IF (E\$ = \".SCR\") THEN GOTO 1000
>
> 120 IF (E\$ = \".VGM\") THEN GOTO 1500
>
> 130 IF (E\$ = \".Z81\") THEN LOAD \*Z81 F\$
>
> 300 GOTO 10
>
> 1000 FAST
>
> 1005 LOAD \*COLOR
>
> 1010 LOAD \*SFSP 32768
>
> 1020 LOAD FAST F\$ CODE 32768
>
> 1030 IF INKEY\$=\"\" THEN GOTO 1030
>
> 1040 LOAD \*COLOR STOP
>
> 1050 LOAD \*SFSP STOP
>
> 1060 GOTO 10
>
> 1500 FAST
>
> 1510 LOAD \*VGM F\$
>
> 1520 LOAD \*VGM THEN RUN
>
> 1530 GOTO 10
>
> 2000 LOAD FAST \"/EXPLORER/EDIT.BIN\" CODE ORG
>
> 2010 RAND USR ORG
>
> 2020 GOTO 10
>
> 3000 LOAD FAST \"/EXPLORER/IMGVIEW.BIN\" CODE ORG
>
> 3010 LET R=USR ORG
>
> 3020 IF R=0 THEN GOTO 10
>
> 3030 SLOW
>
> 3040 CLS
>
> 3050 PRINT \"CANNOT SHOW \";F\$
>
> 3060 IF R=2 THEN LOAD THEN PRINT \"\*BMPERR\"
>
> 3070 PRINT \"PRESS ANY KEY\"
>
> 3080 IF INKEY\$=\"\" THEN GOTO 3080
>
> 3090 GOTO 10
>
> 5000 LOAD THEN CLEAR 32767
>
> 5010 SLOW

Lines 5 and 6 assign the arrows and NEW LINE to the joystick, so the explorer can be driven with it. When you leave with a file selected, the stub collects the name in F\$ and decides by extension: .BMP, .JPG and .I16 are shown with IMGVIEW.BIN (line 3000); .P, .B81, .81, .WAV and .ROM are loaded with LOAD FAST; and .Z81 is restored with LOAD \*Z81 (see 7.7). With the E key, USR returns the name\'s length plus 256 and the editor EDIT.BIN is loaded (line 2000). Lines 1000 and 1500 (.SCR and .VGM) remain for compatibility: those files, like .PEB and .TXT, are handled today by the explorer itself. To load any other extension differently, add your own condition before line 300.

Lines 95 and 5000 put RAMTOP back to 32768, the standard value for a 16K ZX81, which line 15 had lowered to ORG to protect the explorer. Note that it is 32767, not 32768: LOAD THEN CLEAR sets RAMTOP to the given address plus one, and some games hang if RAMTOP doesn\'t hold the standard value.

The SD card image downloaded from the repository already ships configured to boot this way: it includes this startup as /AUTOEXEC.P, so with the interface plugged in, just power on the ZX81 and press RUN then ENTER for the explorer to load and start on its own, with nothing to type (see 5.4, "The AUTOEXEC program").

![](media/image19.png){width="4.2in" height="3.15in"}

*The explorer at the root of the SD*

## Navigation

| **Key**       | **Action**                                            |
|---------------|-------------------------------------------------------|
| **6**         | Move down the list                                    |
| **7**         | Move up the list                                      |
| **1**         | Previous page                                         |
| **2**         | Next page                                             |
| **5**         | Go up to the parent folder                            |
| **8 / ENTER** | Enter the selected folder, or open/load the file      |
| **SPACE**     | Exit to BASIC (with no file selected)                 |
| **.**         | Filter the listing by wildcards (\* ?)                |
| **SHIFT+1**   | Clear the active filter                               |
| **H**         | View the selected file in hexadecimal                 |
| **L**         | View any file as text (not only .TXT)                 |
| **E**         | Edit the file with the text editor (EDIT.BIN)         |
| **SHIFT+E**   | New text file: asks for the name and opens the editor |
| **I**         | Show the IP address (/MAN/IP.TXT)                     |
| **S**         | Open or close the configuration panel                 |
| **K**         | Help screen with the keys                             |

The filter persists while you navigate between folders; it\'s only cleared with SHIFT+1.

## What happens when you select a file

Depending on the extension, ENTER/8 does one of these things without leaving the explorer, or returns the name to BASIC:

| **Extension** | **Behaviour** |
|------------------------------------|------------------------------------|
| **.VGM** | Loaded and starts playing immediately |
| **.PEB** | Same as .VGM, for effects generated with the PEG editor |
| **.SCR** | Shown full-screen (Spectrum capture, 6912 bytes); any key returns to the listing |
| **.TXT** | Opened in the text viewer (see below) |
| **.BMP, .JPG, .I16** | Shown full screen in the 160x100 256-colour mode (IMGVIEW viewer; see Appendix F). With a .BMP or a .JPG, the F key changes the placement; any other key returns to the listing |
| **anything else** | The explorer exits to BASIC with the file name, for the stub to decide what to do |

## File operations

| **Key** | **Action** |
|------------------------------------|------------------------------------|
| **N** | New folder (asks for the name) |
| **D** | Delete the selected file or folder (asks for confirmation; folders are only deleted if empty) |
| **R** | Rename (asks for the new name, pre-filled with the current one) |
| **C** | Mark the selected item to copy |
| **X** | Mark the selected item to move |
| **V** | Paste (copies or moves, depending on what was marked with C/X, into the current folder) |

When you mark something with C or X, the matching letter in the bottom bar turns red as a reminder that something is pending to be pasted.

## Text editing (new folder / rename / filter)

An editor with a real cursor (inserts and deletes at the cursor position, not just at the end):

| **Key**                | **Action**                                       |
|------------------------------------|------------------------------------|
| **letters, digits, .** | Literal character                                |
| **SHIFT+Z/X/C/V**      | : ; ? /                                          |
| **SHIFT+J/K/L**        | \- + =                                           |
| **SHIFT+N/M/.**        | \< \> ,                                          |
| **SHIFT+B**            | \*                                               |
| **SHIFT+SPACE**        | £                                                |
| **SHIFT+5 / SHIFT+8**  | Move the cursor left / right                     |
| **SHIFT+0**            | Delete (the character to the left of the cursor) |
| **SHIFT+1**            | Restore the original name (rename only)          |
| **ENTER**              | Confirm                                          |
| **SPACE**              | Cancel                                           |

## Configuration panel (S)

The S key opens and closes a side panel with the FPGA and music player status, letting you change it without leaving BASIC:

| **Key** | **Action**                                                |
|---------|-----------------------------------------------------------|
| **W**   | Toggle WRX (character generator in the 8-16K RAM)         |
| **F**   | Toggle full paging (FULLPAG)                              |
| **M**   | Toggle MC45                                               |
| **A**   | Toggle the character set between 64 and 128               |
| **J**   | Edit the five joystick keys (up, down, left, right, fire) |
| **T**   | Stop the current music (VGM/PEB)                          |
| **Y**   | Pause it                                                  |
| **U**   | Resume it                                                 |
| **I**   | View /MAN/IP.TXT (the WiFi module\'s IP, if connected)    |

The panel also shows, on its last line, the MCU, ROM and FPGA version (MCU x.y,ROM x.y,FPGA x.y). W/F/M/A/J/T/Y/U only act while the panel is visible.

## Text viewer (.TXT)

| **Key**   | **Action**            |
|-----------|-----------------------|
| **6 / 7** | Next / previous line  |
| **1 / 2** | Previous / next page  |
| **SPACE** | Return to the listing |

## Hex viewer

Opened with the H key on the file selected in the listing (not available for folders):

| **Key** | **Action** |
|------------------------------------|------------------------------------|
| **6 / 7** | Next / previous row |
| **1 / 2** | Previous / next page |
| **G** | Go to an address (hexadecimal) |
| **Z** | Toggle the right-hand column between ASCII and ZX81 character codes |
| **SPACE** | Return to the listing |

## Mouse

With a Bluetooth mouse connected (LOAD \*MOUSE, see 9.10) a pointer appears on screen. The wheel moves the selection; one click selects a row and a second click on it opens it; the right button goes up to the parent folder; and the actions on the bottom bar and in the configuration panel can be clicked too. It needs the FPGA with sim_int 0.21 or later.

## How a file is returned to BASIC

The explorer lives in RAM as loose machine code (loaded with LOAD \... CODE), so it can\'t touch the BASIC program/variable area itself --- it just returns the name of the selected file (for the types it doesn\'t handle internally) and lets the stub decide. On exit:

1\. It copies the name (already in ASCII) to a fixed address, ORG+3 (24579 with the ORG above), which survives the video restore.

2\. It restores standard video mode and the normal memory mapping (identity: each block to its own numbered page).

3\. It returns the name\'s length in BC (0 if you exited with SPACE; plus 256 if editing was requested) --- in ZX81, USR address as a function returns the contents of BC.

## Assembling

With pasmo (http://pasmo.speccy.org/):

> pasmo explorer.asm EXPLORER.BIN

# Appendix K --- The EightyOne-CrossPlatform emulator

The emulator, EightyOne-CrossPlatform, can be downloaded from https://codeberg.org/wilco2009/EightyOne-CrossPlatform

This appendix covers **how to use the SD81 Booster inside the EightyOne emulator**: enabling it, pointing it at a virtual SD card, and working with the emulator\'s windows, menus, snapshots, serial console and hardware debugger.

It does **not** describe the SD81 Booster\'s own commands (LOAD \*\..., PLAY, MAP, \...) or the hardware. For those, see the rest of this manual, which applies unchanged to the emulator.

![](media/image20.png){width="4.0in" height="3.45625in"}

*EightyOne running an SD81 Booster program*

## What is emulated

EightyOne emulates the complete SD81 Booster, not just its commands:

| **Part** | **In the emulator** |
|----------------------|--------------------------------------------------|
| MCU (STM32) | Its protocol on ports \$A7 / \$AF, the file system commands, PLAY, VGM, PEG, speech, RTC, joystick |
| FPGA | 64 × 8 KB memory paging, MC45, Superfast and Spectrum video modes, text modes with wide screens, hardware sprites, double buffer, Chroma81, ZonX81 AY, simulated interrupts |
| Firmware debugger | The firmware\'s own DEBUGGER.cpp, running unchanged, plus the FPGA side of the hardware debugger |
| SD card | A folder on your computer |
| LED and QuickSilva button | Shown and operated from the Serial Console window |

Because the emulator runs the real firmware code for the debugger and the real SD81 ROM (SDBOOST.ROM) for everything else, programs and tools written for the real board behave the same way.

## Enabling the SD81 Booster

1\. Open **Options → Hardware...** (F6).

2\. Select the machine **ZX81**, **TS1000** or **TS1500**. The SD81 Booster is not available on the ZX80, Lambda, R470, TK85, Jupiter Ace or ZX97LE; its checkbox is greyed out there.

3\. Tick **SD81 Booster**.

4\. Press **SD Card...** and choose the folder that will act as the virtual card (see «The virtual SD card»).

5\. Press **Apply / OK**. The machine restarts with the SD81 Booster fitted.

When the SD81 Booster is active, the emulator configures the rest of the machine to match the real board, and those settings are forced:

- Sound: **ZonX81 AY** chip.

- Joystick: **Programmable** (at start-up, the interface\'s factory keys: Q up, A down, O left, P right, Space fire).

- High resolution: **WRX**.

- Colour: **Chroma81**, always on (there is no switch).

- Character generator: **QuickSilva**, enabled by the SD81 ROM when needed.

- The 8--16K area is RAM.

The SD81 Booster setting is stored in the INI file and remembered between sessions. The *Save Configuration* option (**Options → Configuration**) keeps it together with the other hardware settings.

![](media/image21.png){width="4.0in" height="3.4528291776027995in"}

*Options → Hardware: the SD81 Booster box*

## The virtual SD card

The \"SD card\" is a normal folder. Everything the real card would hold is in it:

> \<SD folder\>/
>
> AUTOEXEC.P run when you type RUN (if present)
>
> SYS/
>
> SDBOOST.ROM the SD81 ROM image (required)
>
> DEBUG.BIN the debugger\'s monitor (optional, see «The hardware debugger»)
>
> \<key\>.ROM alternative ROMs (see «Boot keys»)
>
> \... your programs, folders, .Z81 snapshots, VGM files, etc.

### Choosing the folder

- **Options → Hardware... → SD Card...** opens a folder chooser. On the first run it defaults to the SD81 folder next to the emulator.

- You can use any folder. Use the same naming rules as for the real card (see the rest of this manual).

- Changing the folder requires applying the hardware dialog, which restarts the machine.

### The ROM

The emulator reads **\`SYS/SDBOOST.ROM\`** from the virtual SD, exactly as the MCU does on the real board, so you can test a new ROM just by replacing that file and pressing **Hard Reset**.

If the file is missing, the emulator falls back to the ROM loaded by EightyOne\'s own ROM loader. Some functions (loading snapshots through the debugger monitor, for example) need the real SDBOOST.ROM.

### Editing the card while the emulator runs

The folder is read on demand, so you can add or change files with your file manager while the emulator runs. Directory listings (LOAD \*DIR) always show the current contents. A file that the SD81 has open (for example a VGM that is playing) is held open by the emulator, like on the real card, and cannot be deleted from Windows until it is closed.

## Starting up: reset, boot keys and AUTOEXEC

| **Menu** | **What it does** |
|-------------------------------|-----------------------------------------|
| **Control → Hard Reset (Power Cycle)** (Shift+F2) | Reinitialises the machine and the SD81 Booster, as if powered off and on. The ROM is reloaded from the SD. |
| **Control → Soft Reset (RESET Line)** (F2) | Pulses the reset line. The SD81 Booster keeps its state and reloads nothing. |
| **Control → NMI** (Shift+F3) | Generates an NMI. |
| **Control → Pause** (F3) | Pauses the emulation. |

### Boot keys

The SD81 ROM looks at the number keys 0--9 during start-up to choose an alternative ROM (/SYS/\<key\>.ROM). In the emulator, **hold the number key while pressing Hard Reset** (or while the emulator starts). The emulator keeps the keyboard state across the reset so the ROM sees the key, as it does on the real machine.

### AUTOEXEC

If the SD root contains AUTOEXEC.P, the SD81 ROM runs it when you type RUN with no program loaded, as on the real board (see 5.4).

## Display, sound and joystick

### Display

- **Options → Display Settings...** (F5) and **View → Zoom / Border** work as for any machine. The SD81\'s extended screens (Spectrum 256 × 192, Superfast text, wide text modes) are shown in the normal window.

- **Options → TV Emulation...** (F10) adjusts brightness, contrast, colour, noise, ghosting and scanlines. The defaults suit the ZX81 + SD81 Booster combination.

- A reset returns the display to the ZX81 default and switches the Chroma colour off, like the real board.

### Sound

Sound from the AY chips (ZonX81, the FPGA\'s second AY and the MCU\'s AY used by PLAY, VGM and PEG) goes to the emulator\'s audio output. **Options → Sound...** (F8) and **Tools → Sound Output...** apply as usual.

### Joystick

- **Control → Connect Joystick 1/2** connects a physical game controller to the programmable joystick.

- The keyboard mapping can be changed with the JOY command (see the rest of this manual) or from the Hardware dialog.

- **Auto-fire** options are in the Control menu.

## Snapshots

Snapshots are .Z81 files. When the SD81 Booster is active they carry an extra \[SD81BOOSTER\] section with the board\'s state (see DOC/z81_snapshot_format.md for the format). A snapshot made with the SD81 restores the whole state: all 64 pages of memory, the page mapping, video mode, border, Chroma, wide screens, sprites, AY chips, a VGM that was playing, PEG programs, files that were open, and the current directory.

### From the emulator\'s menu

- **File → Save Snapshot...** (F12) saves a snapshot.

- **File → Load Snapshot...** (F11) loads one. Drag and drop onto the window accepts programs and tapes (.P, .81, .B81, .TZX, .TAP...), but not snapshots.

### From the ZX81

- LOAD \*Z81 \"name\" loads a snapshot from the SD card. When the SD81\'s debugger monitor is installed (see «The hardware debugger»), the emulator loads it exactly like the real board does, so sound is silenced while it loads and the VGM, PEG and open files resume at the end.

- Snapshots taken from the hardware debugger (the snap command, or holding the QS button for 3 seconds) are normal .Z81 files and load from the emulator\'s menu too.

### Loading while the SD81 is not enabled

A snapshot with an \[SD81BOOSTER\] section loaded when the SD81 is disabled loads the memory and CPU only; enable the SD81 first to get the complete state.

SD81 Booster snapshots also save and restore FULLPAG and MC45 (they used to be saved but not read back: a game that pages with register B, such as SCUMM v4, broke on loading) and the segment registers CS, DS, ES, SS and SEGMASK with their enable bit (Appendix O). A snapshot taken while the MCU is in the middle of a command cannot resume it: the program stays waiting for it.

## CP/M Disk Manager

**Tools → CP/M Disk Manager...** lets you browse CP/M disk images and copy files between them and your computer, without external tools.

- Supported formats: SD81 **CP/M+ (2 MB)** and SD81 **CP/M 2.2 (250 KB)**.

- You can create a new image, copy files to and from the image, and delete files.

- CP/M itself runs from the SD card (LOAD \*CPM\...); see the rest of this manual. **Help → CP/M Keyboard Map** shows the key mapping for CP/M.

## Debug Window: SD81 Booster panel

**Tools → Debug Window...** (Ctrl+F6) shows an extra **SD81 Booster** panel in its lower-right corner when the board is active. Values are greyed out while the emulator is running and become live when it is stopped.

| **Field** | **Meaning** |
|----------------|--------------------------------------------------------|
| Mode | Current video mode (TEXT, Spectrum, wide, \...) |
| Chroma | Chroma81 mode register |
| HFILE | Display file address |
| Border | Border mode and colour |
| NMI gen | State of the NMI generator (and frames) |
| CDFLAG | FAST/SLOW flag state |
| WRX | WRX high resolution on/off |
| MC45 | MC45 mode: off (code up to \$8000), on (whole range) or on (\$C000) |
| Block / Page | The 8 memory blocks and the 8 KB page currently mapped to each |

The **Live Memory View** (Ctrl+F5) shows the memory as the CPU sees it, with the current mapping.

If the SD81 symbol feature of the Debug Window is used, symbol files (.SYM) are resolved per memory page, so labels in paged code resolve to the right page.

![](media/image22.png){width="5.2in" height="4.200249343832021in"}

*The Debug window, with the SD81 Booster panel at the bottom right*

## The Serial Console

The real board has a USB-C serial port used for diagnostics and for the hardware debugger. The emulator provides the same thing in a window.

Open it with **Tools → SD81 Booster Serial Console...**.

### The window

> \[ input line \] \[QS (hold)\] \[LED\] \[Clear\]
>
> +\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\--+
>
> \| output of the MCU \|
>
> \| \... \|
>
> +\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\-\--+

- **Input line** (top): type a command and press **Enter**. The line is echoed in the output with a \> prefix. The **↑** and **↓** keys recall previous lines.

- **Output**: everything the MCU prints, in a monospaced font. The window keeps the most recent part of a long output.

- **Clear**: empties the output.

- **QS (hold)** and **LED**: see below.

### The QS button and the LED

The board has a **QuickSilva button** and a three-colour **status LED**. In the emulator:

- Press and **hold the QS (hold) button with the mouse**, and release it when the LED shows the colour you want. Releasing performs the action for the time you held it.

- The **LED square** next to the button shows the board\'s LED colour in real time, including blinking.

| **Held for** | **LED** | **On release** |
|------------|---------------------------|----------------------------------|
| less than 1 s | green (or cyan when QuickSilva is off) | toggles QuickSilva |
| 1 -- 3 s | magenta | pause / continue the program (hardware debugger) |
| more than 3 s | yellow | takes a snapshot |

Other LED colours reflect activity: yellow blinking while a snapshot is being written, cyan blinking while one is being loaded, magenta when the program is stopped by the debugger.

| **ℹ** | *The LED and the held-time evaluation update once per emulated frame, so the colour can lag the mouse by up to one frame (20 ms). The button is not evaluated while the emulator itself is paused.* |
|------|------------------------------------------------------------------|

### Console commands

| **Command** | **Action** |
|-----------------------------|-------------------------------------------|
| DBG_PAUSE | Stops the program at the next instruction boundary (hardware debugger) |
| DBG_RELOAD | Reloads /SYS/DEBUG.BIN and resets the Z80 and FPGA |
| DBG_TRACE / DBG_TRACE on / DBG_TRACE off | Shows or changes the tracing of MCU commands in the console |
| DBG_FPGA | Dumps the emulated FPGA and mapper state (emulator only, for diagnostics) |
| Lowercase commands (r, s, m, \...) | The firmware debugger commands (see «The hardware debugger») |

Menu shortcuts: **Control → SD81 hardware debugger: pause** and **reload monitor and reset** send the corresponding DBG\_ commands for you.

Control → SD81 Booster: Bluetooth gamepad chooses the computer\'s gamepad that acts as the Bluetooth gamepad (9.10), and Control → SD81 Booster: open the WiFi module\'s web page opens the WiFi module\'s web page in the browser.

### Messages

The console also shows the MCU\'s status messages. With tracing on (DBG_TRACE on) you will also see a line for each command received from the Z81 (COMMAND=... and AFTER COMMAND=...) that is useful when reporting a problem.

## The hardware debugger

The SD81 Booster has a hardware debugger: the FPGA stops the program at an instruction boundary and calls a small monitor program (/SYS/DEBUG.BIN) kept in memory page 63, and the MCU provides the command line over the serial port. The emulator implements all of it, with the firmware\'s real debugger code, so it behaves like the real board. The commands, the debugger screen and the QS button are described in Appendix L; this section explains how they are operated in the emulator.

### Setting it up

1\. Place the monitor file at **\`SYS/DEBUG.BIN\`** in the SD folder (8 KB at most). It is loaded at every hard reset, and the console prints Debug monitor loaded (/SYS/DEBUG.BIN, ... bytes). If the file is missing, the debugger is off.

2\. Make sure the SD ROM is a version that supports the debugger.

3\. Open **Tools → SD81 Booster Serial Console...**.

### Using it

1\. Pause the program with p in the console, the **Control → SD81 hardware debugger: pause** menu item or the QS button (1--3 s).

2\. Type debugger commands in the input line. The firmware\'s own help lists them all; type ? to see it. In short:

| **Group** | **Commands** |
|-----------------------|-------------------------------------------------|
| Running | p pause, c continue, s \[n\] step, o step over, u step out, g addr run to address |
| Breakpoints and watchpoints | b addr, bc, bl; w r\|w\|io addr |
| Inspecting | r registers, d disassemble, m dump memory, io port |
| Changing | e addr bytes, x reg=val |
| Trace | t, th (history) |
| Symbols | sym file (pasmo .sym); addresses accept symbol or symbol+n |
| Screen | ui shows the debugger\'s own screen on the ZX81 (80 × 24 text); v shows the program\'s video while stopped |
| Snapshots | snap \[-a\] \[name\] writes a .Z81 file |

Numbers are hexadecimal. Programs running in **SLOW** and **FAST** mode are both supported.

### Typical session

> \> p stop the running program
>
> \> r show registers and the current instruction
>
> \> b 8000 set a breakpoint
>
> \> c continue; the program stops at 8000
>
> \> s 5 step five instructions
>
> \> snap save a snapshot of the stopped program
>
> \> c carry on

### Snapshots from the debugger

snap writes a .Z81 file on the SD card (the name defaults to that of the last program loaded). Load it with LOAD \*Z81, with File → Load Snapshot..., or on the real board. By default the pages assigned to some block and those the program has written since the last reset are saved; snap -a saves all 64.

## Command line and INI options

### Command line

The command line only accepts .ini configuration files. Drag and drop onto the window accepts programs and tapes (see Snapshots).

### INI options for automatic starts

Under \[MAIN\] in the INI file:

| **Key** | **Meaning** |
|----------------|--------------------------------------------------------|
| AutoType | A sequence of **keys** typed automatically once the machine has booted, as if typed at the keyboard. \\n is ENTER. Example: AutoType=J\*CD\"MYPROJECT\"\\nR\\n types LOAD \*CD\"MYPROJECT\" then RUN, which runs AUTOEXEC.P from that folder. |

Keys, not text: on a ZX81 LOAD is the single key J; symbols that need SHIFT are handled by the emulator. This is meant for quick start-up and testing, not for normal use.

The SD folder is stored in the INI with the key SD81VirtualSD, and the SD81 on/off state with the key SD81.

## Script mode: automated tests

EightyOne2 can run **with no human intervention**: a text file (the script) tells it which keys to press, how many frames to wait, what to check and what to save. It is meant for automated tests of SD81 Booster programs. Without the environment variables the emulator behaves exactly as always. With them it uses a copy of the INI (new on each run, nothing is saved on exit), normal speed, no frame skipping and no splash screen.

| **Environment variable** | **What for** |
|-----------------------------------|-------------------------------------|
| **EIGHTYONE_TEST=script.txt** | The script to run. |
| **EIGHTYONE_TEST_OUT=folder** | Output folder (by default, the script name without extension plus .out). Screenshots, dumps, snapshots and test.log go there. |
| **EIGHTYONE_TEST_TIMEOUT=seconds** | Real-time limit (300 by default). |
| **EIGHTYONE_TEST_DIR=folder** | **Interactive mode** (see below). The limit becomes an inactivity limit (600 s by default). |

**Exit code:** 0 = OK; 1 = failure (an ASSERT, an error in the script or in the machine, or an unexpected breakpoint); 2 = out of time (UNTIL or real time).

### The script

One order per line; \# starts a comment; words are separated by spaces. Numbers are decimal, \$hex or 0xhex. **Everything is counted in frames** actually executed (not in milliseconds). An order runs at the end of a frame and its effect is seen from the next one.

**Time and input**

| **Order** | **What it does** |
|-----------------------------|-------------------------------------------|
| **WAIT n** | n frames go by. |
| **KEY key n** | Holds the key for n frames, releases it and leaves one more with nothing pressed. Key: a letter, a digit, ENTER, SHIFT, SPACE, DOT; combinations with + (SHIFT+P). |
| **MOUSE x y** | Moves the pointer to x,y (coordinates of the program itself, 0..max_x, 0..max_y as it configured them, whatever the video mode or the window size). It consumes no frames. It fails if the program has not enabled the mouse. |
| **BUTTON button n** | Holds the button for n frames and releases it. LEFT, RIGHT, MIDDLE (combinable with +). |
| **CLICK x y \[button\] \[n\]** | MOUSE x y and, one frame later, BUTTON (LEFT by default, n = 5). |
| **WHEEL n** | n wheel notches (-128..127, positive = away from the user). It consumes no frames. |
| **UNTIL what value max** | Waits until what equals value; if max frames go by: code 2. |
| **EXIT** | Ends with code 0 (the end of the script does the same). |

**Files and checks** (relative names go to the output folder)

| **Order** | **What it does** |
|-----------------------------|-------------------------------------------|
| **SHOT file** | Screenshot (BMP) of the current frame. |
| **DUMP addr len file** | Writes len bytes read from addr (binary). |
| **SNAP file** | Saves a .z81 snapshot. |
| **LOAD file** | Loads a .z81 snapshot (with its SD81 Booster section) between two frames. |
| **ASSERT what value** | What must equal value; otherwise, code 1. |
| **SYMBOLS file \[ADD\]** | Loads a symbol file (any format the debugger reads); ADD adds them to those already loaded. |

**Memory and registers** (they consume no frames; they read and write what the Z80 sees through the SD81 Booster mapper)

| **Order** | **What it does** |
|-----------------------------|-------------------------------------------|
| **POKE addr b \[b\...\]** | Writes bytes like a Z80 write (without segments). |
| **PEEK addr \[len\]** | Logs len bytes (1..4096, 16 per line) or just one. |
| **PEEK reg / REGS** | Logs one Z80 register / all of them. |
| **SET reg value** | Writes a Z80 register. |
| **DISASM addr \[n\]** | Logs n instructions (1 by default, max. 256) disassembled from addr. |

What can be an address, a symbol (with +n or -n) or a register: A F B C D E H L I R IXH IXL IYH IYL, AF BC DE HL IX IY SP PC, AF\' BC\' DE\' HL\', IM IFF1 IFF2 HALT and MCUBUSY (read only: 1 while the SD81 Booster MCU has a command in progress). A memory value greater than 255 is compared as a 16-bit word (little-endian). Symbols are looked up when each order runs, so SYMBOLS can come earlier in the same script.

**Execution control** (it uses the debugger\'s own machinery; its window is created hidden)

| **Order** | **What it does** |
|-----------------------------|-------------------------------------------|
| **STOP / CONTINUE** | Stops the emulation (like the Stop button) / resumes it (like Run). |
| **STEP \[n\]** | Runs n instructions (1 by default); the emulation stays stopped. With HISTORY ON they are recorded in the history. |
| **STEPOVER \[max\] / STEPOUT \[max\]** | Like the debugger\'s Over and Out (max frames, 500 by default). |
| **RUNTO addr \[max\]** | Runs until PC reaches addr (it leaves no breakpoint). |
| **UNTIL BREAK max** | Runs until the emulation stops at a breakpoint. |

With the emulation stopped, the orders that consume no frames keep working; WAIT, KEY, CLICK, BUTTON and UNTIL need it to be running (you have to CONTINUE). If a breakpoint stops the emulation while the script is waiting for something else, the test fails (code 1) and logs the PC.

**Breakpoints:** BREAK \[type\] target \[value\] \[HITS=n\] \[PAGE=n\] \[OFF\]

| **Type** | **It is met when** |
|-----------------------------|-------------------------------------------|
| **EXE (default) addr, a-b, \>=addr, \<=addr, !=addr, symbol** | PC gets there (or into a range). |
| **RD / WR addr \[\[op\]value\]** | A read / write of that address, with an optional value. |
| **IN / OUT port \[\[op\]value\]** | An access to the port with that 16-bit address. |
| **INH / OUTH byte** | An access to a port whose **high** byte is byte. |
| **INL / OUTL byte** | The same for the **low** byte. |
| **MEM addr \[op\]value** | The byte at addr meets the condition (checked after every instruction). |
| **REG reg \[op\]value** | A register meets it (no ranges). |
| **FLAG flag 0 or 1** | A flag: C N PV B3 H B5 Z S. |
| **CYC addr tstates** | The code run since the last time PC was at addr did not take exactly tstates. |

op: = (default), !=, \<=, \>=. HITS=n stops at the n-th hit; PAGE=n only if physical page n is the one mapped at that address (EXE, RD, WR, MEM); OFF creates it disabled. BPLIST (list with numbers and counters), BPDEL n, BPON n, BPOFF n, BPUNLINK n, BPLINK a b (both must be met on the same instruction; only EXE, MEM, REG, FLAG, CYC), BPRESET (counters to zero), UNBREAK (removes all).

**History, profiler and counters**

| **Order** | **What it does** |
|-----------------------------|-------------------------------------------|
| **HISTORY ON, OFF, CLEAR or COUNT** | Records the last 3000 executed instructions (with the registers BEFORE each one). |
| **HISTORY STOPFULL ON or OFF** | Stops the emulation when it fills up (the debugger\'s \"Stop on full\"). |
| **HISTORY n \[file\]** | Logs (or writes to file) the last n instructions disassembled, oldest first. |
| **PROFILE start end \[label\]** | T-state sample between two addresses (the debugger\'s Profiler); it counts while running. |
| **PROFILES / PROFRESET \[n\] / PROFDEL n** | Lists the samples (times, minimum, maximum) / resets them / deletes one. |
| **TSTATES \[RESET\]** | Logs the debugger\'s T-state counter / resets it. |
| **IOLOG** | Logs the last 4 port accesses. |
| **SKIPNMI ON or OFF** | The debugger\'s \"Skip NMI\" (it also applies to INT, as there). |

### Interactive mode

With EIGHTYONE_TEST_DIR=folder the emulator **starts once and stays open**, watching the folder. A client (a script, another application\...) drops a file cmd.ID.txt with one or more orders of the same language (it writes it as cmd.ID.tmp and renames it so that it appears complete); the emulator runs them and writes resp.ID.txt with what the orders logged (bytes from PEEK, REGS, SHOT paths\...) and a last line: OK or ERROR n: reason. Batches are handled in name order. An error **does not close the emulator**: it aborts the batch (releases keys and buttons, forgets a pending step or RUNTO) and the next one can carry on (for example with CONTINUE). EXIT (answered with OK) closes it. folder/ready.txt appears when the first frame has run. If EIGHTYONE_TEST is also set, that script runs first as the batch init (resp.init.txt). Relative file names are relative to that folder.

### Example

\# boot, press ENTER, wait for the program to reach \$8000 and capture

WAIT 100

KEY ENTER 5

BREAK EXE \$8000

UNTIL BREAK 500

REGS

ASSERT PC \$8000

SHOT screen

SNAP state

EXIT

It is launched with (PowerShell): \$env:EIGHTYONE_TEST=\"script.txt\"; .\\EightyOne.exe; the exit code (\$LASTEXITCODE) says whether it passed.

### Not implemented (design limits)

Ranges in BREAK REG (the breakpoint keeps a single value); the Watch, Memory and Symbols windows and tracing; editing a breakpoint without deleting it; linking with AND when creating it (BPLINK has to be used); \< and \> in ASSERT. Not tested: PAGE=n and Linux.

## Differences from the real hardware

The emulator reproduces the board, but some things are different by nature:

- **The SD card is a folder.** There are no FAT-format limits, the card is never \"removed\", and file names follow the host file system (Windows is case-insensitive).

- **Timing.** The MCU and the SD are instantaneous compared with the real thing; programs that depend on SD speed run faster. VGM, PLAY and PEG timing follow the host clock.

- **Firmware and FPGA update commands** (LOAD \*FPGA, firmware update) have no effect in the emulator.

- **Hardware not present:** Wi-Fi and the file server, the real-time clock battery (BAT) and the board\'s LEDs other than the status LED.

- **Serial Console** replaces the USB-C serial terminal; there is no baud rate or port to configure.

- The status LED and the QS button are operated with the mouse in the console window; the real board\'s physical button feel (short vs long press) is reproduced by how long you hold the mouse button.

## Troubleshooting

| **Problem** | **What to check** |
|-------------------------------|-----------------------------------------|
| The SD81 Booster checkbox is greyed out | The selected machine does not support it. Choose ZX81, TS1000 or TS1500. |
| Black screen / nothing runs after enabling it | SYS/SDBOOST.ROM is missing or not valid in the SD folder. Check the SD path in **Hardware → SD Card...**. |
| LOAD \*Z81 shows a black screen at the end | Use a recent SDBOOST.ROM; with an old ROM the snapshot cannot be loaded through the debugger monitor. Loading from **File → Load Snapshot...** always works. |
| The console says \"No debug monitor loaded\" | SYS/DEBUG.BIN is missing or larger than 8 KB. Add it and use **Hard Reset** (or DBG_RELOAD). |
| The console shows nothing | Press **Clear** and send a command; check that **Tools → SD81 Booster Serial Console...** is the window you are typing in. |
| A file cannot be deleted from Windows | The emulator holds it open (for example a playing VGM). Stop the playback from the program or reset the machine. |
| The display is wrong after switching modes | Do a **Hard Reset**. If you can reproduce it, save a snapshot and report it. |
| Sound from the AY chips is missing | Check **Options → Sound...**, that sound output is enabled, and that the SD81 is active (it forces the ZonX81 AY). |

If you need to report a problem, turn tracing on with DBG_TRACE on, reproduce it, and copy the console output.

# Appendix L --- Hardware debugger

The SD81 Booster includes a hardware debugger: it can stop any program at any time, show its registers and memory, run it step by step, set breakpoints and watchpoints, save the whole machine state to a snapshot and load it back. The program does not need to be prepared for it.

## What you need

The debugger is a small machine code monitor, /SYS/DEBUG.BIN, which the interface loads at power-up into an extended RAM page reserved for it (page 63). If the file is not on the SD card the debugger is not available and everything else works as usual. The MCU firmware, the ROM and the FPGA must come from the same package version.

It can be used in four ways: with the QuickSilva button and the ZX81 keyboard, with nothing else; from the USB console (see 15.4); from a web browser, with the WiFi module; and from the program itself, with the OUT trap.

## The QuickSilva button

| **Press** | **What it does** |
|------------------------------------|------------------------------------|
| **Short (under 1 s)** | Toggles QuickSilva, as always. |
| **1 to 3 s (the LED turns magenta)** | Pause: the program stops and the debugger screen appears. With the program stopped, another 1 to 3 s press resumes it. |
| **Over 3 s (the LED turns yellow)** | Snapshot: saves the state to a .Z81 file and the program carries on. |

While the program is stopped the STAT LED is magenta. A program in SLOW mode stops when it reaches its next video interrupt.

## The debugger screen

![](media/image23.png){width="4.8in" height="3.4285706474190727in"}

*The debugger screen, with the program stopped (emulator)=== REPLACE*

The EightyOne emulator does not yet have the ring scroll of the 160-pixel modes, so there the background does not move properly: the game is meant for the real hardware. \|\|\| The game also works in the EightyOne emulator.

When paused with the button, an 80-column screen appears on the ZX81 itself with the registers, the flags, the breakpoints, the disassembly around the PC (highlighted), the stack and a memory dump. It is driven with the ZX81 keyboard and each key acts when released. Addresses are typed in hex: with 4 digits they are taken at once, with fewer press ENTER, and any other key cancels.

| **Key** | **Action** |
|------------------------------------|------------------------------------|
| **S** | One step: runs one instruction. |
| **O** | Step over: CALL, RST, DJNZ, LDIR and the like run in full. |
| **U** | Step out of the current routine (to the return address on the stack). |
| **C / SPACE** | Continue. |
| **G address** | Run to that address. |
| **B address** | Set or clear a breakpoint (B ENTER: at the PC). |
| **W R/W/I address** | Read, write or I/O watchpoint: stops right after the access (W ENTER clears it). |
| **R register value** | Change a register: P (PC), S (SP), A (AF), B (BC), D (DE), H (HL), X (IX), Y (IY), I. |
| **E address bytes ENTER** | Write bytes to memory (2 digits each). |
| **D address** | Disassemble from that address (D ENTER: back to the PC). |
| **M address** | Memory dump from that address. 5, 6, 7 and 8 move it. |
| **T number** | Trace: runs that many instructions one by one (T ENTER: up to a breakpoint). SPACE stops it. |
| **H** | Swaps the disassembly for the last instructions run (see Trace and history). |
| **V** | Show the program\'s screen (V goes back to the debugger). |
| **Z** | Snapshot, staying stopped. |
| **L** | Load the last snapshot saved in this session. |
| **Q** | Hide the debugger screen (the program\'s screen stays). |

On the program\'s screen (after V or Q) the keyboard is still active: S saves a snapshot and carries on, Z saves a snapshot, L loads the last one, C or SPACE continue and V goes back to the debugger. Once opened, the debugger screen comes up at every stop (breakpoint, step\...) until it is turned off from the console with ui.

## Snapshots

A snapshot saves the whole machine state to the SD card, in an extended EightyOne .Z81 format: memory, registers, the extended RAM pages and their assignment, the control POKEs, the Chroma81 colours, the sprites, the sound chips and the interface state (current directory, open files, VGM music\...).

It is saved in the current folder with the name of the last program loaded plus a number (MAZOGS001.Z81, MAZOGS002.Z81\...), or NONAME001.Z81 if nothing has been loaded. Save it with the QS button (over 3 s), with Z on the debugger screen (or S on the program\'s screen, which also carries on) or from the console:

> snap \[-a\] \[NAME\]

By default the extended RAM pages assigned to some block are saved, plus those the program has written since the last reset (page 63, the debugger\'s, never). A LOAD does not clear that record, so a program that loads its data from the SD card in several goes keeps everything. With -a all 64 pages are saved. To load it back, use LOAD \*Z81 \"NAME.Z81\" (see 7.7), the file explorer or L on the debugger screen.

## The USB console

With the USB-C port connected to a PC and a serial terminal open (see 15.4), everything above is available as text commands; h lists them all. Numbers are hex and an address can also be a symbol. The main ones:

| **Command** | **What it does** |
|------------------------------------|------------------------------------|
| **p / c** | Pause / continue. |
| **s \[n\]** | n steps (1). |
| **o / u** | Step over / step out. |
| **g addr** | Run to addr. |
| **b addr / bc \[addr\] / bl** | Set / clear one or all / list breakpoints. |
| **w r\|w\|io addr / w** | Set / clear the watchpoint. |
| **r / x reg=value** | Show the registers / change one. |
| **d \[addr\] \[n\] / m addr \[n\]** | Disassemble / memory dump. |
| **e addr bytes / io port \[value\]** | Write to memory / read or write a port. |
| **snap \[-a\] \[name\]** | Snapshot. |
| **t \[n\] / th \[n\]** | Slow trace / show the last instructions. |
| **tron / troff** | History on / off. |
| **sym \[file \| ! \| -\]** | Load / reload / clear the symbols. |
| **ui** | Debugger screen on the ZX81 on / off. |
| **v / v addr** | With the program stopped, show its screen in Superfast text / its WRX bitmap at addr. |

## From a web browser

With the WiFi module (see 9.7), the page http://IP-address/debug, linked from the file server as Debugger, shows the debugger in panels: disassembly (click the margin to set or clear a breakpoint, double click a line to run to it), registers and flags (click to change a register), breakpoints and watchpoint, stack, memory dump (click a byte to change it) and a console with the same commands as the USB one. The MCU and the WiFi module firmware must be updated together. Below the panels, Screen capture (the Capture button) draws in the browser the image the ZX81 is showing: it stops the program for a moment (of the order of tenths of a second, depending on the mode), reads what it needs from the video memory and lets it carry on. It is a photo, not video: the link speed does not allow more. It draws native ZX81, Superfast text of 32, 70 and 80 columns, HiRes and Spectrum, with the Chroma81 colour, the fine scroll and the sprites in both formats and the extras (with their limit of 12 per line, though not the time limit of the extras). If the program is already stopped, the capture does not make it carry on. Modes it does not recognise, such as WRX with the font in I, are not drawn. The border is the Chroma81 one; in Spectrum mode it is not known and is drawn the same. The cap console command makes the capture without the web (only for testing). If the program uses an alternative D_FILE (POKE 2096-2098), the capture also brings the system one and the alternative D_FILE checkbox chooses which one is drawn with an older FPGA: in that case the interface cannot know whether the FPGA has the alternative one active (a POKE 2045,85 switches it off and going back to 170 does not switch it on), so if the image comes out mixed up, try the other option. The sprites checkbox shows or hides them; unchecked before capturing, they are not read and the capture is faster. The capture\'s information line says whether the video state (mode, alternative D_FILE and attributes, double buffer) comes from the FPGA, which reports it from the version of this package, or was deduced from the POKEs; if it comes from the FPGA the checkbox is disabled, since there is nothing to choose. Below the capture there is a ZX81 keyboard: click its keys (SHIFT stays down until the next key) or tick \"use my keyboard\" so that the keys of your computer go to the ZX81. Letters, digits, ENTER, the full stop and the space bar go straight through; symbols are sent with the SHIFT they need on the ZX81 (for example, the quote is SHIFT+P), Backspace is RUBOUT (SHIFT+0), the arrows are SHIFT+5 to SHIFT+8 and Escape is BREAK (SHIFT+SPACE). The keys reach the ZX81 as if they were really pressed, also for the debugger screen. If the page stops sending (it is closed, the connection is lost), the interface releases all the keys after 1.5 seconds. The FPGA, the MCU firmware and the WiFi module firmware must be updated together.

Open the page with the module\'s IP address (LOAD THEN PRINT \"\*IP\") rather than with the name sd81booster.local: on some computers the browser takes 10 to 30 seconds to resolve the name on every operation and the commands seem slow.

Commands that need the program stopped (breakpoints, registers, memory, steps) warn with a red line at the top if the program is running: press Pause first. In the page\'s console, History is th 20, Trace 100 runs 100 instructions in slow trace and Symbols reloads the symbol file (see Symbols).

## Symbols

If next to the program there is a symbol file with the same name and the .SYM extension (MYGAME.P and MYGAME.SYM), it is read when the program is loaded: the disassembly shows the labels and addresses can be typed by name (b LOOP, g START+10). It is the file the pasmo assembler writes when given a third argument:

> pasmo mygame.asm mygame.bin MYGAME.SYM

It can also be loaded by hand with sym FILE.SYM. The symbols are read when the program is loaded and are not read again by themselves: if you reassemble and change the .SYM without loading the program again, the debugger keeps the old one and the labels show at addresses that are no longer the program\'s. sym ! reloads it, and sym alone says how many symbols there are and from which file. In the web page the Symbols button does the same and, with a name typed in the box next to it, loads that file.

## Trace and history

The interface keeps noting the address of every instruction the program runs, without slowing it down: when it stops, for whatever reason, th 20 in the console (or H on the debugger screen) shows the last instructions that led there. troff and tron turn it off and on.

The slow trace (t n in the console, or T on the screen) runs n instructions one by one and also notes the registers before each one, which th shows. It runs at about 200 instructions per second.

## For programmers: the OUT trap

A program can stop itself at a given point by writing 16 to port \$3FEF; if the debugger is not loaded, nothing happens:

> LD BC,\$3FEF
>
> LD A,16
>
> OUT (C),A

## Limitations

- Extended RAM page 63 and port \$3FEF are reserved for the debugger; the hardware scrolling of Appendix F also uses port \$3FEF.

- A breakpoint in code that is loaded later (or that the program overwrites) is lost. For those cases, use G or a write watchpoint.

- If the program stops in the middle of an SD operation (a LOAD, for instance), let it carry on before using other debugger functions.

- While stopped, a SLOW or FAST program has no picture of its own: V shows it in Superfast text. Programs that make their own picture (WRX, pseudo hi-res) may not look right.

- With CP/M running (block 0 in RAM) the sprites and the control POKEs are off; the rest of the debugger works the same (see Appendix I).

# Appendix M --- Networking for programmers: MQTT and turn-based games

The WiFi module (9.7) includes an MQTT client, cryptographic hashing and random numbers, all through AT commands. You type them in the TELNET terminal (9.8) or a program of your own sends them through the interface\'s network bridge (the MCU\'s NET_READ and NET_WRITE commands, see section 15). On top of that, the Z80 has a library of rooms and signed messages (net.inc) and a controller for turn-based games (game.inc), which are what the games in 9.9 use. The sources are in EXAMPLES/NETCHAT and EXAMPLES/NETGAME in the repository.

## MQTT commands

| **Command** | **What it does** |
|------------------------------------|------------------------------------|
| **AT+MQTT=host,port\[,tls\[,user,password\]\]** | Connects to that server. tls is 0 or 1. Blocks for up to about 8 seconds if the server does not answer. |
| **AT+MQTT** | With no arguments: tries the servers in /SYS/NET.CFG in order, remembers the last one that worked and moves to the next if one fails three times in a row. |
| **AT+MQTTID=string** | Sets the client identifier (by default, sd81- and 8 random hexadecimal characters). |
| **AT+MQTTWILL=topic,retain,text** | Last-will message: published if the connection drops without a goodbye. Send it before connecting. |
| **AT+MQTTSUB=topic\[,qos\]** | Subscribes to a topic (wildcards + and \# allowed). Waits up to 3 seconds for the confirmation. |
| **AT+MQTTUNSUB=topic** | Cancels the subscription. |
| **AT+MQTTPUB=topic,qos,retain,len** | Publishes a message: the modem answers \> and then len bytes are sent as they are (any value, up to 120). With len 0 it publishes an empty message, which clears the retained one. With qos 1 it waits 3 seconds for the confirmation and retries once. |
| **AT+MQTTRX** | Takes a message from the queue: +MQTTRX:topic,len, a line break and the len bytes; or just OK if there is none. |
| **AT+MQTT?** | Status: +MQTT:state,server,queued,lost,error. |
| **AT+MQTTCLOSE** | Closes the MQTT session. ATZ closes the MQTT session and the TCP socket and forgets everything. |

- Data goes by length, in binary: the modem does not interpret the bytes that follow the \>.

- Reception is by polling (AT+MQTTRX), never with messages that appear by themselves. The module keeps up to 8 messages of 128 bytes; when full it drops the oldest and counts it in lost. A message over 120 bytes or with a topic over 64 is dropped.

- There is a single MQTT session, independent of the TCP socket of ATDT. It reconnects by itself, waiting 2, 4, 8, 16 and 30 seconds, and subscribes again to whatever it was subscribed to.

## Cryptographic hashing and random numbers

| **Command** | **What it does** |
|------------------------------------|------------------------------------|
| **AT+SHA256=len** | The modem answers \> and len bytes are sent. Returns +SHA256: and 64 hexadecimal characters. |
| **AT+HMAC=keylen,datalen** | After the \>, the key and the data one after the other. Returns +HMAC: and 64 hexadecimal characters (HMAC-SHA256). |
| **AT+RAND=n** | Returns +RAND: and n random bytes in hexadecimal (n up to 32), from the module\'s generator. |

## The servers: /SYS/NET.CFG

A text file in the SYS folder of the SD card, with one server per line (up to 6): broker, the name, the port and, if TLS is needed, the word tls. Blank lines, lines that start with \# and malformed lines are ignored. Without the file (or without any valid line) these three are used, without TLS:

> broker test.mosquitto.org 1883
>
> broker broker.emqx.io 1883
>
> broker broker.hivemq.com 1883

They are public test servers, with no guarantee of service. AT+MQTT with arguments ignores the file.

## States and errors

| **Value** | **Meaning** |
|------------------------------------|------------------------------------|
| **state 0 / 1 / 2 / 3** | off / connecting / connected / reconnecting |
| **error 0** | none (it is the last error: it clears when a connection succeeds) |
| **error 1** | no WiFi |
| **error 2** | cannot open the TCP socket |
| **error 3** | the server rejects the connection |
| **error 4** | timeout |
| **error 5** | bad arguments |
| **error 6** | queue or buffer full |
| **error 7** | no MQTT session |
| **error 8** | no confirmation for a qos 1 message |

## Rooms and messages in the games

Anyone can read the topics of a public server, so the room code is not in the topic. The code is 10 characters from an alphabet of 32 (50 bits), taken from AT+RAND. The topic is sd81/ followed by the first 12 hexadecimal digits of SHA256(\"topic\"+code), and the key is SHA256(\"key\"+code) in hexadecimal, used as it is as the HMAC key. Whoever sees the topic does not get the code.

Each player publishes, retained and with qos 1, to \<topic\>/0 (whoever created the room) or \<topic\>/1 (whoever joined). The message is: version (1 byte), sequence (2, starting at a random value and going up per sender), turn (2), data (0 to 100) and the first 8 bytes of the HMAC of everything before. The receiver drops what does not verify, what comes from its own slot and a repeated sequence.

Presence goes in \<topic\>/p0 and \<topic\>/p1, retained: 1 on entering and 0 on leaving; the last-will message publishes the 0 if the connection drops without a goodbye (the server takes about 90 seconds to notice). Before entering, the library reads both presences: that is how it knows whether the room is full, does not exist or a place has to be taken again.

This protects against pranks, not against a determined attacker: 50 bits can be broken offline, and the data travels in the clear.

## The net.inc library and the game.inc controller

net.inc (EXAMPLES/NETCHAT) is included in the program and needs about 1.2 KB of working RAM, whose address is defined with NB_BASE. Routines: net_init, room_new, room_join, room_send, room_poll, room_leave and, for a game loop, room_poll_send and room_poll_recv (the poll in two steps, which lets you draw in between). They return a code in A: 0 fine, 1 the modem said ERROR, 2 timeout, 3 unexpected answer, 4 invalid code, 5 message too long, 6 room full, 7 the room does not exist, 8 the room existed but is empty (a slot has to be chosen with room_join_as).

game.inc (EXAMPLES/NETGAME) is the controller of a turn-based game: the move, the turn, the state hash, the full state, the rematch and the reconnection. It knows nothing about the rules: the game defines six routines, G_STATE_LEN (the size of the state) and G_MOVE_LEN (1 or 2 bytes per move). Player 1 moves on an even move number and player 2 on an odd one.

| **Routine** | **What it does** |
|------------------------------------|------------------------------------|
| **g_reset** | Sets up the starting position. |
| **g_valid** | HL = the move, B = the player: returns CF = 1 if it is not legal. |
| **g_apply** | HL = the move, B = the player: makes it. |
| **g_winner** | A = 0 goes on, 1 or 2 that player wins, 3 draw. |
| **g_save / g_load** | HL = destination / source: the G_STATE_LEN bytes of the state. |

The controller\'s messages are: 1 move (with the hash of the resulting state), 2 I ask for the state, 3 full state and 4 rematch; any mismatch is fixed by asking for the full state. The source of connect4.asm is the shortest example and chess.asm the most complete one (HiRes, clocks).

**Variable-length moves and large state:**

Scrabble does not fit the format above: a move is up to 21 bytes long and the state is 355. So game.inc has two more options, which the other games leave at 0. With G_MOVE_VAR = 1, G_MOVE_LEN is the maximum and the first byte of the move is its length (counted whole): only that part is sent, \[1\]\[move\]\[hash\]. With G_BIG = 1 the state does not fit in a 100-byte message: it is sent in chunks of 96 bytes, \[3\]\[chunk number\]\[how many\]\[data\], which the receiver gathers in a buffer and loads when all have arrived; the state digest is computed by the game (the g_hash routine, without copying the state). After sending the state, if the last move was by the sender, it sends that move again, so that it is the last thing retained on the server. They cannot be used with G_CLOCK.

Scrabble (EXAMPLES/NETGAME/scrabble.asm, with scrabble.inc, dict.inc, scrabble_ui.inc, scrabble_in.inc and scrabble_game.inc) is an example of both options. Its move is \[L\]\[type\]\[data\]: type 1 play (x, y, direction, n and the tiles), 2 pass, 3 exchange (n and the tiles). The language and the bag seed are not sent: they come from the room code (the first letter and the 10 letters, with the room\'s game number), so both computers shuffle the same bag without telling each other anything. The program takes about 13 KB and loads at \$4400 (CLEAR 17407), not at \$5000, because it would not fit; all code has to stay below \$8000.

**Real time: netq.inc:**

net.inc waits for the modem\'s answer after every command, and that is no good for a real-time game. EXAMPLES/NETCHAT/netq.inc, included after net.inc, sends and receives short messages without ever waiting: nq_send puts the message in an output queue; nq_pump, once per frame, flushes the queue to the modem and reads what has arrived with a line parser; nq_get gives the last complete message from the rival (A = length, 0 = none). nq_open (blocking, once, with the room already created) leaves the subscription only on the rival\'s topic, and nq_close (up to 1.2 s) leaves the modem clean before going back to net.inc. It does not sign the messages (no HMAC). SPORTS sends one 15-byte message per frame with this layer. EXAMPLES/NETLAT measures the latency layer by layer (Z80, MCU and ESP32), with real MQTT.

## Trying it by hand

With the TELNET terminal (9.8), type these lines on two interfaces, or on just one and publish with a desktop MQTT client (for example mosquitto_pub):

> AT+MQTT=test.mosquitto.org,1883
>
> AT+MQTTSUB=sd81test/hello,1
>
> AT+MQTTPUB=sd81test/hello,1,0,5
>
> \>hello
>
> AT+MQTTRX
>
> AT+MQTT?

# Appendix N --- Bluetooth for programmers: mouse, keyboard and gamepad

The Bluetooth mouse, keyboard and gamepad (9.10) are read by the ESP32 (BLE client) and sent over the UART to the STM32. For the mouse, the STM32 integrates the movements into an absolute position (x from 0 to 255, y from 0 to 191, at 4 counts per pixel; the fractional remainder is carried over) and copies it to the FPGA. The Z80 only reads. The mouse has two routes; the keyboard and the gamepad, one (command 78).

## The mouse: the debugger port, index 20

This is the route for games: no waits, about 100 µs. It needs the FPGA with sim_int 0.21 or later.

ld bc,\$3FEF

ld a,\$24

out (c),a ; selects the mouse, takes a snapshot

in a,(c) ; x

in a,(c) ; y

\... ; 8 reads in all

| **Byte** | **Contents** |
|-------------|-----------------------------------------------------------|
| **0** | x, 0 to 255 |
| **1** | y, 0 to 191 |
| **2** | Buttons: bit 0 left, bit 1 right, bit 2 middle |
| **3** | Wheel: 8-bit counter that wraps around |
| **4** | rawx: unclipped horizontal movement, 8-bit counter that wraps around |
| **5** | rawy: the same, vertical |
| **6** | seq: changes with every new mouse packet |
| **7** | Status: bit 0 = mouse connected |

For relative movement, subtract the previous reading (the wheel, rawx and rawy wrap around at 8 bits, so the 8-bit subtraction always works). The pointer advances at the end of each IN. A new OUT \$24 starts again and takes a new snapshot. The other indexes of the port (Appendix L) do not change. Example routine: EXAMPLES/MOUSE/mouseport.inc (mp_read).

## The mouse: MCU command 77

For doing once per program the centring, configuring and pairing, or for simple programs. The read uses a busy wait and takes about 0.3 ms.

| **Op** | **Z80 to MCU / MCU to Z80** | **Function** |
|--------|--------------------|---------------------------------------------|
| **0** | 77, 0 / x, y, buttons, dx, dy, wheel, status (7 bytes) | Read. dx, dy and wheel: what has moved since the previous read, signed and saturated to -128..127; they are cleared on reading. Status: bit 0, something has arrived from the mouse since it started; bit 1, there is new data since the previous read |
| **1** | 77, 1 / status | Centre the cursor |
| **2** | 77, 2, max_x, max_y, div / status | Set range and sensitivity. 0 = do not change. Defaults 255, 191 and 4 counts per pixel |
| **3** | 77, 3, order, argument / 0 accepted, 0x80 invalid order | Pairing order: 1 pair (argument = seconds, 0 = 60), 2 connect, 3 forget, 4 enable, 5 stop |
| **4** | 77, 4 / status, seconds | Module status: bit 0 connected, bit 1 pairing, bit 2 enabled, bit 3 a mouse is stored, bit 7 the module has already answered (with bit 7 at 0 the rest is not valid); seconds left of the window |
| **5** | 77, 5 / 16 ZX81 characters and a 0 byte | Status text (that of LOAD \*MOUSE) |
| **other** | 77, op / 0x80 | Invalid op |

The handshake is that of NET_READ and NET_WRITE (one clock toggle per byte). The STM32 cannot start frames with the ESP32: it leaves the order pending and the ESP32 picks it up in about 0.5 s, so the status (op 4) takes a moment to reflect it. The characters of op 5 are in ZX81 code (space = 0, digits 28 to 37, letters 38 to 63), ready to print. Code and examples in EXAMPLES/MOUSE (mouse.inc, mouseble.asm, mousetest.asm).

|  |  |
|:----:|------------------------------------------------------------------|
| **ℹ** | *The orders and the status (ops 3 to 5) need the WiFi module with the firmware that carries the mouse; without it, op 4 returns bit 7 at 0 and op 5 answers NO WIFI MODULE.* |

## The keyboard and the gamepad: MCU command 78

It has the same handshake as 77. An older STM32 answers 0x80 to the ops it does not know.

| **Op** | **Z80 to MCU / MCU to Z80** | **Function** |
|--------|--------------------|--------------------------------------------|
| **0** | 78, 0 / buttons lo, buttons hi, D-pad, lx, ly, rx, ry, lt, rt, status (10 bytes) | Read the gamepad. The sticks (lx to ry) are signed, from -127 to 127; the triggers (lt, rt), from 0 to 255. Status: bit 0 connected (a frame arrived less than 300 ms ago), bit 1 new data since the previous read |
| **1** | 78, 1, n, n codes / status | Keys of the buttons, from bit 0 to n-1 (n from 1 to 16) |
| **2** | 78, 2, 0 or 1 / status | Whether the gamepad presses keys (1, the default) or not (0). It is not stored: at power-up it always presses them |
| **3** | 78, 3, device, order, argument / 0 accepted, 0x80 invalid | Pairing order. Device: 0 mouse, 1 keyboard, 2 gamepad. Order: 1 pair (argument = seconds, 0 = 60), 2 connect, 3 forget, 4 enable, 5 stop |
| **4** | 78, 4, device / status, seconds | Status, with the same bits as op 4 of 77 |
| **5** | 78, 5, device / 16 ZX81 characters and status | Status text: CONNECTED, PAIRING 45S, PASSKEY 123456, SEARCHING, DISABLED, NO MOUSE / NO KEYBOARD / NO GAMEPAD, NO WIFI MODULE. With an invalid device, NO WIFI MODULE and status 0x80 |
| **6** | 78, 6, 0 or 1 / status | Keyboard mode: 0 text, 1 game. Status: bit 0 keyboard connected, bit 7 invalid parameter |
| **7** | 78, 7, n, n codes / status | Gamepad keys (LOAD \*PAD \"string\"): UP, DOWN, LEFT, RIGHT, A, B, X, Y, LB, RB, LT, RT, SELECT, START, L3, R3, HOME; n from 0 to 17 (those beyond n do not change; 0 goes back to the defaults). Status: bit 7 = some code is invalid (that one is left with no key) |
| **8** | 78, 8, 0 or 1 / status | Keyboard layout: 0 Spanish, 1 US |
| **9** | 78, 9 / UP, DOWN, LEFT, RIGHT, FIRE, status | The five keys of the DB9 joystick (LOAD \*JOY), as ZX81 characters (0 = space) |
| **10** | 78, 10 / n = 17, 17 codes, status | The 17 codes of op 7. n comes first because codes 128 and 255 carry bit 7. Status: bit 0 gamepad connected |
| **other** | 78, op / 0x80 | Invalid op |

**Key codes** (ops 1 and 7): they are the ZX81 characters of LOAD \*JOY. 0 = no key; 1 to 63 = the key of that character (letters, digits, \< = 19 = NEW LINE, \* = 23 = SHIFT); 128 = SPACE (128 to 191 mean the same as 0 to 63: bit 7 does not count); 118 is also NEW LINE; 255 = the same as LOAD \*JOY (the direction, or the fire key if it is a button). Any other code gives 0x80 and that button is left with no key. By default, the four directions, A and B are 255, START is NEW LINE and the rest 0: with nothing configured, the gamepad behaves like the DB9 joystick.

As with the mouse, the STM32 does not start frames with the ESP32: the ESP32 picks up the pairing and mode orders in about 0.5 s. The file /SYS/JOYPAD.CFG (the joystick and gamepad keys) and the WiFi module\'s settings (keyboard mode and layout) are described in 9.6 and 9.10.

# Appendix O --- Z80 segments CS, DS, ES and SS

The memory mapper (15.3) sets the page of each 8 KB block. Segments, in the style of those of the 8086, add to that page an offset that depends on the type of Z80 access: one for code, one for data reads, one for writes and one for the stack. With them a program can, for example, have its code and its data at the same logical addresses but in different pages, or copy a block from one page to another with a single LDIR without changing the mapper. They need the FPGA with segments (sim_int 0.22 or later).

## Programming model

The segment is added to the page given by the mapper, modulo 64, and only in the blocks marked by SEGMASK; in the rest, and with all the registers at 0 (as after a reset), everything is exactly as always. Pages are 8 KB: a segment of 1 moves the block to the next page. A window of several blocks sees consecutive pages starting from the mapper\'s base plus the segment, so with DS the whole data window moves at once. With simple paging (5-bit pages) the sum wraps around at 32 instead of 64.

| **Register** | **Value of B** | **What it is** |
|--------------|-------------|---------------------------------------------|
| **CS** | \$C0 | Code segment: opcodes and operands (6 bits) |
| **DS** | \$C1 | Data read segment (6 bits) |
| **ES** | \$C2 | Data write segment (6 bits) |
| **SEGMASK** | \$C3 | One bit per 8 KB block (bit 0 is block 0): in which ones the segments act |
| **SS** | \$C4 | Stack segment (6 bits). 0 = the stack with no segment |

They are written with OUT (C),A, with C = \$EF and B = \$C0 plus the register number (that is, at ports \$C0EF to \$C4EF), and read with IN A,(C).

**Enabling and disabling them.** It is register 12 of the debugger port \$3FEF: OUT \$44 selects the register and the next OUT gives it its value (bit 0: 1 enables, 0 disables). While it is 0 everything goes as always, whatever the other registers hold: a program can prepare them and enable them all at once. It is read with OUT \$25 and an IN (index 21, bit 0). After a reset it is disabled.

ld bc,\$3FEF

ld a,\$44

out (c),a ; selects register 12

ld a,1

out (c),a ; 1 = segments enabled

## What goes through each segment

| **Z80 access** | **Segment** |
|--------------------------------|----------------------------------------|
| **Opcodes (M1) and instruction operands** | CS |
| **Data read** | DS |
| **Data write** | ES |
| **Read-modify-write (INC and DEC (HL), the CB instructions with (HL) except BIT, DD CB and FD CB, RLD, RRD): the read and the write** | DS |
| **The stack: PUSH, POP, CALL, RET, RST, EX (SP),HL, RETI, RETN and the response to an interrupt** | SS |
| **Refresh and input/output** | None |

A stack with SS other than 0 lets each process have its own in its own page, at the same logical addresses. Beware: local variables reached with (IX+d) or with an (HL) pointer are data and go through DS, so with SS different from DS they are read from another page.

## Rules and limitations

- In SLOW, the stack cannot be in a SEGMASK block: the FPGA has no /NMI pin and cannot reliably tell the response to an NMI. In FAST and Superfast there is no NMI and there is no restriction.

- CS only acts where the ZX81 can execute code: below \$8000 and, with MC45 (11.3), in the upper area that MC45 lets execute. In the rest of the upper area there are only video reads, which see the mapper without offset.

- DS and ES in blocks 2 and 3 (system variables, D-file and BASIC) or in block 0 (ROM) are the program\'s responsibility: the ROM reads and writes there.

- Changing CS while executing in an offset block changes the code under the program\'s feet, just like rewriting the mapper.

- Writing through ES to a visible block behaves the same as paging that block.

- The debugger monitor (Appendix L) suspends the segments while it is active.

Test program: EXAMPLES/SEGTEST (11 tests: the registers and the enable bit, DS, ES, LDIR, INC (HL), the DD CB instructions, CS with a CALL to another page and the stack with SS = 0 and SS = 3). It destroys the contents of pages 20 to 24.

*User Manual SD81 Booster v1.0 --- Open hardware and open source software*
