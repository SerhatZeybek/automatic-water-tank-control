# Ladder networks of PLC_PRG

The diagrams were redrawn from the connections in `codesys/Automatic_Water_Tank.xml`. The expressions under the diagrams show the same logic in text form. They are only for reading; the original program is in Ladder Diagram.

## Network 1: Start Button Edge Detection

![Network 1](../images/ladder/network_1.png)

`R_TRIG` gives a pulse for one cycle when START is pressed. If the button stays pressed or gets stuck, the system does not start again by itself after a stop or an alarm reset.

## Network 2: Reset Button Edge Detection

![Network 2](../images/ladder/network_2.png)

Each press of RESET ALARM can clear the alarm only once. A stuck reset button cannot hide new alarms.

## Network 3: System Start/Stop Control

![Network 3](../images/ladder/network_3.png)

```
SystemRun := NOT StopButton AND NOT FillAlarm AND (StartPulse OR SystemRun)
```

The `SystemRun` contact keeps the system on after the start pulse. STOP and the alarm are in series, so either of them stops the system.

## Network 4: Automatic Filling Control

![Network 4](../images/ladder/network_4.png)

```
AutoRequest := SystemRun AND AutoMode AND NOT HighSensor AND (NOT LowSensor OR AutoRequest)
```

The request starts below 20 % and is held until 80 %. Without the `AutoRequest` contact, the pump would stop at 20 %.

## Network 5: Automatic and Manual Pump Control

![Network 5](../images/ladder/network_5.png)

```
Pump := SystemRun AND NOT HighSensor AND NOT FillAlarm
        AND (AutoRequest OR (NOT AutoMode AND ManualFill))
```

The two branches are the automatic request and the manual button. The upper sensor and the alarm stop the pump in both modes.

Networks 4 and 5 in CODESYS while the simulation is running in AUTO mode:

![Networks 4 and 5 online](../images/ladder/networks_4_5_online.png)

## Network 6: Filling Timeout Monitoring

![Network 6](../images/ladder/network_6.png)

The timer counts while the pump runs. After 10 s without a stop, `FillTimeout` becomes TRUE. A normal filling from an empty tank takes about 4 s.

## Network 7: Alarm Latching and Reset

![Network 7](../images/ladder/network_7.png)

```
FillAlarm := FillTimeout OR (FillAlarm AND NOT ResetPulse)
```

The timer resets when the pump stops, so the alarm is latched to keep it visible. Setting the alarm has priority over the reset.
