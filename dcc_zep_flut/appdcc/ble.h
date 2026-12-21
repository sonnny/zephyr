///// start ble.h
#ifndef BLE_H
#define BLE_H

#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#include <zephyr/kernel.h>
#include <zephyr/bluetooth/bluetooth.h>
#include <zephyr/bluetooth/gatt.h>
#include <zephyr/bluetooth/uuid.h>
#include <zephyr/sys/printk.h>

#include "pulse_dcc.h"

/* Custom 128-bit UUIDs for Service and Characteristic */
#define BT_UUID_CUSTOM_SERVICE_VAL \
	BT_UUID_128_ENCODE(0x12345678, 0x1234, 0x5678, 0x1234, 0x56789abcdef0)
#define BT_UUID_CUSTOM_CHAR_VAL \
	BT_UUID_128_ENCODE(0x12345678, 0x1234, 0x5678, 0x1234, 0x56789abcdef1)

static struct bt_uuid_128 custom_service_uuid = BT_UUID_INIT_128(BT_UUID_CUSTOM_SERVICE_VAL);
static struct bt_uuid_128 custom_char_uuid    = BT_UUID_INIT_128(BT_UUID_CUSTOM_CHAR_VAL);

/* Backing variable for our characteristic */
static char msg_buf[32] = "Empty";
static uint8_t buffer[4] = {0};
static size_t buf_len = sizeof(buffer) / sizeof(buffer[0]);
char *words[5];
int count = 0;

static ssize_t on_msg_write(struct bt_conn *conn, const struct bt_gatt_attr *attr,
  const void *buf, uint16_t len, uint16_t offset, uint8_t flags) {

  if (offset + len >= sizeof(msg_buf)) return BT_GATT_ERR(BT_ATT_ERR_INVALID_OFFSET);
  memcpy(msg_buf + offset, buf, len);
  msg_buf[offset + len] = '\0';
 //printk("received: %s\n", msg_buf);

 char *token = strtok(msg_buf, " ");

 while (token != NULL && count < 5) {
   words[count] = token;
   count++;
   token = strtok(NULL, " ");}
//printk("words0: %s\n",words[0]);
//printk("words1: %s\n",words[1]);
//printk("words2: %s\n",words[2]);
  //char *address = strtok(msg_buf, " ");
  //char *speed_code = strtok(NULL, " ");
  //char *speed = strtok(NULL, " ");

  buffer[0] = atoi(words[0]);
  buffer[1] = atoi(words[1]);
  buffer[2] = atoi(words[2]);
  buffer[3] = buffer[0] ^ buffer[1] ^ buffer[2];
  pulse_dcc_send(buffer, buf_len);
  count = 0;

  return len;}

/* Statically define and register the GATT Service */
BT_GATT_SERVICE_DEFINE(custom_svc,
	BT_GATT_PRIMARY_SERVICE(&custom_service_uuid),
	BT_GATT_CHARACTERISTIC(&custom_char_uuid.uuid,
			       BT_GATT_CHRC_READ | BT_GATT_CHRC_WRITE,
			       BT_GATT_PERM_READ | BT_GATT_PERM_WRITE,
			       NULL, on_msg_write, msg_buf),
);

/* Advertising data packets */
static const struct bt_data ad[] = {
	BT_DATA_BYTES(BT_DATA_FLAGS, (BT_LE_AD_GENERAL | BT_LE_AD_NO_BREDR)),
	BT_DATA_BYTES(BT_DATA_UUID128_ALL, BT_UUID_CUSTOM_SERVICE_VAL),
};

static const struct bt_data sd[] = {
	BT_DATA(BT_DATA_NAME_COMPLETE, CONFIG_BT_DEVICE_NAME, sizeof(CONFIG_BT_DEVICE_NAME) - 1),
};

/* Connection callbacks */
static void connected(struct bt_conn *conn, uint8_t err) {
	if (err) {
		printk("Connection failed (err 0x%02x)", err);
		return;}
	printk("connected\n");}

static void disconnected(struct bt_conn *conn, uint8_t reason)
{ int err;
	printk("Disconnected (reason 0x%02x)", reason);
	err = bt_le_adv_start(BT_LE_ADV_CONN_FAST_1, ad, ARRAY_SIZE(ad), sd, ARRAY_SIZE(sd));
	if (err) {
		printk("Advertising failed to start (err %d)", err);
		return;}

    printk("advertise successfully started\n");

}

BT_CONN_CB_DEFINE(conn_callbacks) = {
	.connected = connected,
	.disconnected = disconnected,
};

int ble_init() {
  int err;

  err = bt_enable(NULL);
  if (err) {
    printk("Bluetooth init failed (err %d)", err);
	return 0;}

    printk("ble initialized\n");

	err = bt_le_adv_start(BT_LE_ADV_CONN_FAST_1, ad, ARRAY_SIZE(ad), sd, ARRAY_SIZE(sd));
	if (err) {
		printk("Advertising failed to start (err %d)", err);
		return 0;}

    printk("advertise successfully started\n");
	return 0;}

#endif
///// end ble.h