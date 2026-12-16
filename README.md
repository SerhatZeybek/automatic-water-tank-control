# Automatic Water Tank Control System

A PLC project that keeps the water level of a tank between 20 % and 80 %. The control logic is written in Ladder Diagram, the tank is simulated in Structured Text, and the operator controls the system from an HMI screen.

The project was developed and tested in the CODESYS simulation. No physical PLC, sensor or pump was used.

![HMI during automatic filling](images/hmi/02_Automatic_Filling.png)

## Features

- Automatic filling with two level limits (start below 20 %, stop at 80 %)
- Manual filling while a button is held
- Start/stop control with latching and edge detection (`R_TRIG`)
- Alarm when the pump runs for 10 s without stopping (`TON`)
- Latched alarm with reset; the system must be started again after a reset
- Pump fault simulation for testing the alarm
- HMI with buttons, lamps, level bar, water level and fill time

## How it works

![System structure](images/diagrams/architecture.png)

`MainTask` runs every 20 ms. It calls `PLC_PRG` first and `TankSimulation` second.

- `PLC_PRG` (Ladder Diagram) reads the buttons and level sensors and controls the pump.
- `TankSimulation` (Structured Text) calculates the water level and the two sensor signals.
- `Tank_HMI` is the operator screen.

In AUTO mode the pump stays on from 20 % to 80 % and then stays off until the level falls below 20 % again. This prevents frequent pump starts around a single limit.

![Water level and pump in AUTO mode](images/diagrams/auto_cycle.png)

*Calculated from the program code with a 20 ms cycle. It is not a CODESYS trace.*

## Ladder networks

| Network | Function |
|---|---|
| 1. Start Button Edge Detection | One-cycle pulse when START is pressed |
| 2. Reset Button Edge Detection | One-cycle pulse when RESET ALARM is pressed |
| 3. System Start/Stop Control | Latches `SystemRun`; STOP and the alarm break the latch |
| 4. Automatic Filling Control | Holds the filling request from 20 % to 80 % |
| 5. Automatic and Manual Pump Control | Controls the pump in both modes |
| 6. Filling Timeout Monitoring | Sets `FillTimeout` after 10 s of pump running |
| 7. Alarm Latching and Reset | Keeps the alarm ON until it is reset |

Networks 4 and 5 in CODESYS during automatic filling (blue parts are active):

![Networks 4 and 5 online in CODESYS](images/ladder/networks_4_5_online.png)

The level is already above 20 %, so the `LowSensor` contact is open, but the `AutoRequest` contact keeps the pump on.

All seven networks are explained in [docs/ladder_networks.md](docs/ladder_networks.md). The diagrams there were redrawn from the PLCopen XML export.

## Tests

The functions below were tested by hand in the simulation.

| Test | Result |
|---|---|
| Start, stop and restart | Worked as expected |
| Automatic filling, stop at 80 %, refill below 20 % | Worked as expected |
| Manual filling while the button is held | Worked as expected |
| Holding MANUAL FILL at 80 % | Level stays at the limit, but the pump switches quickly (see below) |
| Pump fault, alarm after 10 s | Worked as expected |
| Alarm reset and restart | Worked as expected |

| Manual mode at the upper limit | Alarm after a pump fault |
|---|---|
| ![Manual mode](images/hmi/04_Manual_Mode.png) | ![Alarm](images/hmi/05_Fault_Alarm.png) |

## Repository structure

```
automatic-water-tank-control/
├── codesys/
│   ├── Automatic_Water_Tank.project    CODESYS project
│   └── Automatic_Water_Tank.xml        PLCopen XML export
├── src/
│   ├── TankSimulation.st               Structured Text program
│   └── PLC_PRG_variables.st            Variables of the Ladder program
├── docs/
│   ├── Automatic_Water_Tank_Report.pdf Technical report
│   └── ladder_networks.md              Explanation of the seven networks
├── images/
│   ├── hmi/                            HMI screenshots
│   ├── ladder/                         Ladder diagrams
│   └── diagrams/                       System diagrams
├── .gitignore
└── README.md
```

## How to run

1. Install CODESYS V3.5 SP22 Patch 6 or a compatible version.
2. Open `codesys/Automatic_Water_Tank.project`.
3. Select **Online > Simulation**, then log in and start the application.
4. Open `Tank_HMI` and press START.

The project has been opened on only one computer so far. Another installation may ask for missing libraries.

## Known limitations

- In MANUAL mode the pump switches on and off quickly at 80 % while the button is held. A latch or a lower restart limit is needed.
- The timeout measures only the running time of the pump. It does not measure flow or show the cause of a fault.
- The alarm can be reset while the fault is still active.
- The LOW LEVEL lamp is ON when the level is above 20 %, so its name can be misunderstood.
- The tank model is simplified and its speed depends on the cycle time.

More details and planned improvements are in the [technical report](docs/Automatic_Water_Tank_Report.pdf).

## Third-party graphics

The tank and pump pictures on the HMI are external SVG files and were not created by me. The rights to these pictures belong to their owners.

## Author

Serhat Zeybek, Electrical and Electronics Engineering, Abdullah Gül University

[LinkedIn](https://www.linkedin.com/in/serhat-zeybek)
