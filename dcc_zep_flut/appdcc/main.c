////// start main.c
/*
dcc demo using zephyr pulse io on xiao esp32s3

compiling for my own setup:

assume current directory ~/Projects/appzep/example-application

source ~/Projects/zephyrproject/.venv/bin/activate
/usr/bin/west build -p always -b xiao_esp32s3/esp32s3/procpu appdcc
/usr/bin/west flash --esp-device /dev/ttyACM0

sudo tio /dev/ttyUSB0 (to see prinkt)
*/

#include <zephyr/kernel.h>
#include <zephyr/device.h>
#include <zephyr/drivers/pulse_io.h>
#include <zephyr/sys/printk.h>

#include "pulse_dcc.h"
#include "ble.h"

int main() {

uint8_t idle[3] = {0};

pulse_dcc_init();
ble_init();

while (1) {
  pulse_dcc_send(idle, 0); // 0 length is idle packet
  k_msleep(30);}
return 0;}
///// stop main.c

