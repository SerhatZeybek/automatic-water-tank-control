PROGRAM TankSimulation
VAR
    WaterLevel : REAL := 0.0;
    PumpFault : BOOL := FALSE;
    ModeText : STRING := 'AUTO';
END_VAR

IF PLC_PRG.Pump AND NOT PumpFault THEN
    WaterLevel := WaterLevel + 0.4;
ELSE
    WaterLevel := WaterLevel - 0.2;
END_IF;

IF WaterLevel > 100.0 THEN
    WaterLevel := 100.0;
END_IF;

IF WaterLevel < 0.0 THEN
    WaterLevel := 0.0;
END_IF;

PLC_PRG.LowSensor := WaterLevel >= 20.0;
PLC_PRG.HighSensor := WaterLevel >= 80.0;
IF PLC_PRG.AutoMode THEN
    ModeText := 'AUTO';
ELSE
    ModeText := 'MANUAL';
END_IF;
