PROGRAM PLC_PRG
VAR_INPUT
    LowSensor : BOOL := FALSE;
    HighSensor : BOOL := FALSE;
END_VAR
VAR
    Pump : BOOL := FALSE;
    StartButton : BOOL := FALSE;
    StopButton : BOOL := FALSE;
    SystemRun : BOOL := FALSE;
    AutoMode : BOOL := TRUE;
    ManualFill : BOOL := FALSE;
    AutoRequest : BOOL := FALSE;
    FillTimer : TON;
    FillTimeout : BOOL := FALSE;
    FillAlarm : BOOL := FALSE;
    ResetAlarm : BOOL := FALSE;
    StartTrigger : R_TRIG;
    StartPulse : BOOL := FALSE;
    ResetTrigger : R_TRIG;
    ResetPulse : BOOL := FALSE;
    FillElapsed : TIME := T#0ms;
END_VAR
