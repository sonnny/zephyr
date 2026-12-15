///// start pulse_dcc.h
/*
 * todo fix 3 byte packet (not idle)
 *
 */


#ifndef PULSE_DCC_H
#define PULSE_DCC_H

#include <zephyr/kernel.h>
#include <zephyr/device.h>
#include <zephyr/drivers/pulse_io.h>
#include <zephyr/sys/printk.h>

static const struct pulse_symbol BIT1_HI = {
	  .level = 1, .duration = 58 };
static const struct pulse_symbol BIT1_LO = {
	  .level = 0, .duration = 58 };

static const struct pulse_symbol BIT0_HI = {
	  .level = 1, .duration = 100 };
static const struct pulse_symbol BIT0_LO = {
	  .level = 0, .duration = 100 };

/*
 * symbol length calculations
 * 14 bit * 2 = 28
 each byte + sync = 18 * number of bytes
 * 3 bit stop

 * for 4 byte = 103
 * for 3 byte = 85
 */
#define SYM4BYTE_LEN 103
#define SYM3BYTE_LEN  85
#define IDLE_PACKET    0

#define RMT_NODE DT_NODELABEL(rmt)
const struct device *rmt_dev = DEVICE_DT_GET(RMT_NODE);
struct pulse_io_channel *chan = NULL;
int ret;

struct pulse_symbol symbols4_byte[SYM4BYTE_LEN];
struct pulse_symbol symbols3_byte[SYM3BYTE_LEN];
struct pulse_symbol symbols_idle[SYM3BYTE_LEN];

struct pulse_io_tx_req req4 = {
  .symbols = symbols4_byte,
  .count = ARRAY_SIZE(symbols4_byte),};

struct pulse_io_tx_req req3 = {
  .symbols = symbols3_byte,
  .count = ARRAY_SIZE(symbols3_byte),};

struct pulse_io_tx_req req_idle = {
  .symbols = symbols_idle,
  .count = ARRAY_SIZE(symbols_idle),};

/*
 * function construct_idle_packet
 *
 * on init construct idle packet
 * idle packet content will not change
 *
 */
void construct_idle_packet() {
size_t temp_idx = 0;
uint8_t idle[3] = {0xFF, 0x00, 0xFF}; // idle packet
  for (int i=0; i < 14; i++) {
    symbols_idle[temp_idx++] = BIT1_HI;
	symbols_idle[temp_idx++] = BIT1_LO;}

  // prepend each byte with 0 bit for sync
  for (int each_byte = 0; each_byte < sizeof(idle); each_byte++) {

	// sync
	symbols_idle[temp_idx++] = BIT0_HI;
	symbols_idle[temp_idx++] = BIT0_LO;

    // each byte
	for (int bit = 7; bit >= 0; bit--) {
	  if (idle[each_byte] & (1 << bit)) {
	    symbols_idle[temp_idx++] = BIT1_HI;
	    symbols_idle[temp_idx++] = BIT1_LO;
	  } else {
	    symbols_idle[temp_idx++] = BIT0_HI;
	    symbols_idle[temp_idx++] = BIT0_LO;
	}}} // for each byte loop

  // stop bit
  symbols_idle[temp_idx++] = BIT1_HI;
  symbols_idle[temp_idx++] = BIT1_LO;
  symbols_idle[temp_idx++] = BIT1_HI;}

/*
 * function pulse_dcc_init()
 *
 * check if rmt is ready
 * reserver channel 0
 * config channel 0
 * pre assingned preamble to packet
 * call construct idle packet
 *
 */
int pulse_dcc_init() {

size_t temp_idx = 0;

if (!device_is_ready(rmt_dev)) {
  printk("RMT Pulse IO device not ready\n");
  return -ENODEV;}

 /* 1. Reserve RMT channel 0 */
 ret = pulse_io_channel_get(rmt_dev, 0, &chan);
 if (ret < 0) {
   printk("Failed to get channel (%d)\n", ret);
   return ret;}

/* 2. Configure channel for arbitrary {level, duration} symbols at 1 MHz (1 tick = 1 us) */
 struct pulse_io_config cfg = {
   .mode = PULSE_IO_MODE_SYMBOL,
   .dir = PULSE_IO_DIR_TX,
   .resolution_hz = 1000000,};

  ret = pulse_io_channel_configure(rmt_dev, chan, &cfg);
    if (ret < 0) {
	  printk("Failed to configure channel (%d)\n", ret);
	  pulse_io_channel_release(rmt_dev, chan);
	  return ret;}

  // preamble 4 bytes
  for (int i=0; i < 14; i++) {
    symbols4_byte[temp_idx++] = BIT1_HI;
	symbols4_byte[temp_idx++] = BIT1_LO;}

  temp_idx = 0;

  // preamble 3 bytes
  for (int i=0; i < 14; i++) {
    symbols3_byte[temp_idx++] = BIT1_HI;
	symbols3_byte[temp_idx++] = BIT1_LO;}

  construct_idle_packet();

  return 0;}

/*
 * function construct_4byte_send
 *
 */
void construct_4byte_send(uint8_t *data, size_t len) {
  size_t idx = 28;

  // prepend each byte with 0 bit for sync
  for (int each_byte = 0; each_byte < len; each_byte++) {

	// sync
	symbols4_byte[idx++] = BIT0_HI;
	symbols4_byte[idx++] = BIT0_LO;

    // each byte
	for (int bit = 7; bit >= 0; bit--) {
	  if (data[each_byte] & (1 << bit)) {
	    symbols4_byte[idx++] = BIT1_HI;
	    symbols4_byte[idx++] = BIT1_LO;
	  } else {
	    symbols4_byte[idx++] = BIT0_HI;
	    symbols4_byte[idx++] = BIT0_LO;
	}}} // for each byte loop

  // stop bit
  symbols4_byte[idx++] = BIT1_HI;
  symbols4_byte[idx++] = BIT1_LO;
  symbols4_byte[idx++] = BIT1_HI;

  // send packet
  for (int i = 0; i < 3; i++) { ret = pulse_io_transmit_sync(rmt_dev, chan, &req4, K_MSEC(100));
  if (ret < 0) {
    printk("Transmit idle failed  (%d)\n", ret);}
    k_msleep(10);}
}

/*
 * function pulse_dcc_send
 *
 */
void pulse_dcc_send(uint8_t *data, size_t len) {

  switch (len) {

    case IDLE_PACKET:
      // send idle packet
      for (int i = 0; i < 3; i++) {
      ret = pulse_io_transmit_sync(rmt_dev, chan, &req_idle,     K_MSEC(100));
    if (ret < 0) {
			printk("Transmit idle failed  (%d)\n", ret);}
	k_msleep(10);}
    break; // idle is 0 len

    case 3:
    case 4: construct_4byte_send(data, len);
            break;

  default: break;

  }//switch
}

#endif
///// end pulse_dcc.h