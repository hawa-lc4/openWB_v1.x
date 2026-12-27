#!/usr/bin/env python
# coding: utf8
import sys
import time
import RPi.GPIO as GPIO
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# place LED GPIO settings for configured load points here
# LP2
if (sys.argv[2] == "lp2"):
    Lbl = 26
    Lgn = 22
    Lrt = 27
    Linv = 1
# LP1
else:
    Lbl = 6
    Lgn = 5
    Lrt = 0
    Linv = 1

# global part starting here
if (Linv == 1):
    LOn = LOW
    LOff = HIGH
else:
    LOn = HIGH
    LOff = LOW

GPIO.setup(Lbl, GPIO.OUT)
GPIO.setup(Lgn, GPIO.OUT)
GPIO.setup(Lrt, GPIO.OUT)
GPIO.output(Lbl, GPIO.LOff)
GPIO.output(Lgn, GPIO.LOff)
GPIO.output(Lrt, GPIO.LOff)

if (sys.argv[1] == "aus"):
    GPIO.output(Lbl, GPIO.LOff)
    GPIO.output(Lgn, GPIO.LOff)
    GPIO.output(Lrt, GPIO.LOff)
if (sys.argv[1] == "aus1"):
    GPIO.output(Lbl, GPIO.LOff)
if (sys.argv[1] == "aus2"):
    GPIO.output(Lgn, GPIO.LOff)
if (sys.argv[1] == "aus3"):
    GPIO.output(Lrt, GPIO.LOff)
if (sys.argv[1] == "aus12"):
    GPIO.output(Lbl, GPIO.LOff)
    GPIO.output(Lgn, GPIO.LOff)
if (sys.argv[1] == "aus13"):
    GPIO.output(Lbl, GPIO.LOff)
    GPIO.output(Lrt, GPIO.LOff)
if (sys.argv[1] == "aus23"):
    GPIO.output(Lrt, GPIO.LOff)
    GPIO.output(Lgn, GPIO.LOff)

if (sys.argv[1] == "an"):
    GPIO.output(Lbl, GPIO.LOn)
    GPIO.output(Lgn, GPIO.LOn)
    GPIO.output(Lrt, GPIO.LOn)
if (sys.argv[1] == "an1"):
    GPIO.output(Lbl, GPIO.LOn)
if (sys.argv[1] == "an2"):
    GPIO.output(Lgn, GPIO.LOn)
if (sys.argv[1] == "an3"):
    GPIO.output(Lrt, GPIO.LOn)
if (sys.argv[1] == "an12"):
    GPIO.output(Lbl, GPIO.LOn)
    GPIO.output(Lgn, GPIO.LOn)
if (sys.argv[1] == "an13"):
    GPIO.output(Lbl, GPIO.LOn)
    GPIO.output(Lrt, GPIO.LOn)
if (sys.argv[1] == "an23"):
    GPIO.output(Lrt, GPIO.LOn)
    GPIO.output(Lgn, GPIO.LOn)

if (sys.argv[1] == "blink1"):
    while True:
        GPIO.output(Lbl, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lbl, GPIO.LOff)
        time.sleep(2)
if (sys.argv[1] == "blink2"):
    while True:
        GPIO.output(Lgn, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lgn, GPIO.LOff)
        time.sleep(2)
if (sys.argv[1] == "blink3"):
    while True:
        GPIO.output(Lrt, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lrt, GPIO.LOff)
        time.sleep(2)
if (sys.argv[1] == "blink12"):
    while True:
        GPIO.output(Lbl, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lbl, GPIO.LOff)
        GPIO.output(Lgn, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lgn, GPIO.LOff)
if (sys.argv[1] == "blink13"):
    while True:
        GPIO.output(Lbl, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lbl, GPIO.LOff)
        GPIO.output(Lrt, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lrt, GPIO.LOff)
if (sys.argv[1] == "blink23"):
    while True:
        GPIO.output(Lgn, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lgn, GPIO.LOff)
        GPIO.output(Lrt, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lrt, GPIO.LOff)

if (sys.argv[1] == "startup"):
    n = 0
    while n < 5:
        GPIO.output(Lbl, GPIO.LOn)
        GPIO.output(Lgn, GPIO.LOn)
        GPIO.output(Lrt, GPIO.LOn)
        time.sleep(2)
        GPIO.output(Lbl, GPIO.LOff)
        GPIO.output(Lgn, GPIO.LOff)
        GPIO.output(Lrt, GPIO.LOff)
        time.sleep(2)
        n += 1
    time.sleep(1)
    GPIO.output(Lbl, GPIO.LOn)
    time.sleep(3)
    GPIO.output(Lgn, GPIO.LOn)
    time.sleep(3)
    GPIO.output(Lrt, GPIO.LOn)
    time.sleep(3)
    GPIO.output(Lbl, GPIO.LOff)
    time.sleep(3)
    GPIO.output(Lgn, GPIO.LOff)
    time.sleep(3)
    GPIO.output(Lrt, GPIO.LOff)
