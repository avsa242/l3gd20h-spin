{
----------------------------------------------------------------------------------------------------
    Filename:       L3GD20H-Demo.spin
    Description:    Demo of the L3GD20H driver
        * 3DoF data output
    Author:         Jesse Burt
    Started:        Jul 11, 2020
    Updated:        Dec 17, 2026
    Copyright (c) 2026 - See end of file for terms of use.
----------------------------------------------------------------------------------------------------
}
' Uncomment one of the pairs of lines below for alternate connectivity options.
' The default if nothing is specified, is a PASM-based I2C engine
' NOTE: If using I2C, CS should be tied high.

' Uncomment the two lines below to use SPI
'#define L3G_SPI
'#pragma exportdef(L3G_SPI)

' Uncomment the two lines below to use SPI (bytecode-based engine)
'#define L3G_SPI_BC
'#pragma exportdef(L3G_SPI_BC)

' Uncomment the two lines below to use I2C (bytecode-based engine)
'#define L3G_I2C_BC
'#pragma exportdef(L3G_I2C_BC)

CON

    _clkmode    = xtal1+pll16x
    _xinfreq    = 5_000_000


OBJ

    ser:    "com.serial.terminal.ansi" | SER_BAUD=115_200
    sensor: "sensor.gyroscope.3dof.l3gd20h" | {I2C} SCL=1, SDA=2, I2C_FREQ=400_000, I2C_ADDR=0,...
                                            {SPI} CS=0, SCK=1, MOSI=2, MISO=3, SPI_FREQ=1_000_000
    ' NOTE: When using I2C, I2C_ADDR can be 0, or any non-zero value to use the alternate address.
    time:   "time"


PUB main() | a[3], g[3]

    setup()
    sensor.preset_active()

    repeat
        repeat
        until sensor.gyro_data_rdy()             ' wait for new mag data

        ' copy gyroscope data (micro-degrees per second) to an array here
        sensor.gyro_dps(@g[sensor.X_AXIS], @g[sensor.Y_AXIS], @g[sensor.Z_AXIS])

        ser.pos_xy(0, 3)
        show_data(@"Gyro (dps):  ", g[sensor.X_AXIS], g[sensor.Y_AXIS], g[sensor.Z_AXIS])

        if ( ser.getchar_noblock() == "c" )     ' press "c" to calibrate/zero the sensors
            cal_gyro()


PUB show_data(p_str, x, y, z) | axis, tmp[3], sign

    longmove(@tmp, @x, 3)

    ser.str(p_str)
    repeat axis from 0 to 2
        ' The sign is normally taken from the whole part and just displayed.
        ' Because we're showing values divided by 1_000_000, it won't show negative until the value
        '   reaches -1_000_000 or less, so values like -0_800_000 will display without the '-',
        '   so process the sign display separately here
        if ( tmp[axis] < 0 )
            sign := "-"
        else
            sign := " "
        ser.printf(@"%c%d.%06.6d     ", sign, ...
                                        abs(tmp[axis] / 1_000_000), ...
                                        abs(tmp[axis] // 1_000_000) )
    ser.newline()


PUB cal_gyro()
' Calibrate the gyroscope
    ser.pos_xy(0, 4)
    ser.str(@"Calibrating gyroscope...")
    sensor.calibrate_gyro()
    ser.pos_xy(0, 4)
    ser.clear_ln()


PUB setup()

    ser.start()
    time.msleep(20)
    ser.clear()
    ser.strln(@"Serial terminal started")

    if ( sensor.start() )
        ser.str(@"L3G driver (")
        if ( sensor._model == sensor.MODEL_L3GD20H )
            ser.str(@"L3GD20H")
        elseif ( sensor._model == sensor.MODEL_L3G4200D )
            ser.str(@"L3G4200D")
        ser.strln(@") started")
    else
        ser.strln(@"L3G driver failed to start - halting")
        repeat


DAT
{
Copyright 2026 Jesse Burt

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
associated documentation files (the "Software"), to deal in the Software without restriction,
including without limitation the rights to use, copy, modify, merge, publish, distribute,
sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or
substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT
OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
}

