///// start source.dart
import 'package:flutter/material.dart';
import 'package:flutter_code_view/flutter_code_view.dart';

class Source extends StatelessWidget {
Source({super.key});

@override Widget build(BuildContext context) {

return SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  padding: const EdgeInsets.all(6.0),
  child: FlutterCodeView(
    source: '''

///// start main.dart
import 'package:flutter/material.dart';
import './connect.dart';
import './app.dart';
import './settings.dart';
import './globals.dart';
import './source.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
MyApp({super.key});
@override Widget build(BuildContext context) {
return MaterialApp(
  scaffoldMessengerKey: rootScaffoldMessengerKey,
  home: Home());}}

class Home extends StatefulWidget {
Home({super.key});
@override State<Home> createState() => _Home();}

class _Home extends State<Home> {
int selectedIndex = 0;

static List<Widget> widgetOptions = <Widget>[
Connect(),
App(),
Settings(),
Source()];

void onItemTapped(int index){
setState((){ selectedIndex = index; });}

@override Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('dcc multi train demo')),

body: Center(child: widgetOptions.elementAt(selectedIndex)),

bottomNavigationBar: BottomNavigationBar(
type: BottomNavigationBarType.fixed,
items: const <BottomNavigationBarItem>[

BottomNavigationBarItem(icon: Icon(Icons.bluetooth),
label: 'connect'),

BottomNavigationBarItem(icon: Icon(Icons.train),
label: 'train'),

BottomNavigationBarItem(icon: Icon(Icons.settings),
label: 'settings'),

BottomNavigationBarItem(icon: Icon(Icons.notes),
label: 'source')],

currentIndex: selectedIndex,
selectedItemColor: Colors.blue[800],
onTap: onItemTapped)

);}}
///// end main.dart
///// start ble.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:universal_ble/universal_ble.dart';

class Ble extends GetxController {

final String uuid_service = '12345678-1234-5678-1234-56789abcdef0';
final String uuid_char = '12345678-1234-5678-1234-56789abcdef1';
BleCharacteristic? tx;
var status = 'not connected...'.obs;
var train1Address = ' '.obs;
var train2Address = ' '.obs;
var train3Address = ' '.obs;

void saveAddresses(String train1, String train2, String train3) {
  train1Address.value = train1;
  train2Address.value = train2;
  train3Address.value = train3;
}

void send(val) async {
Uint8List data=utf8.encode(val);
await tx?.write(data, withResponse: true);}

void scan(String prefix) {UniversalBle.startScan(scanFilter:
ScanFilter(withNamePrefix:[prefix]));}

void listen() async {
status.value='press enter prefix';
UniversalBle.onScanResult=(dev) async{
await dev.connect(); bool isConnected=await dev.isConnected;
print(dev);
if(isConnected){await UniversalBle.stopScan();
  tx = await dev.getCharacteristic(uuid_char,
    service: uuid_service);}
status.value='connected';};}}
///// end ble.dart
///// start globals.dart
import 'package:flutter/material.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
///// end globals.dart
///// start connect.dart
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import './ble.dart';

class Connect extends StatefulWidget {
Connect({super.key});
@override State<Connect> createState() => _Connect();}

class _Connect extends State<Connect> {
final Ble ble = Get.put(Ble());
final TextEditingController _controller = TextEditingController();
String _submittedText = '';

@override void initState() {
super.initState();
ble.listen();}

@override void dispose() {
_controller.dispose();
super.dispose();}

@override Widget build(BuildContext context){
return Center(child: Column(mainAxisSize: MainAxisSize.min,
children: [
Text('click settings to change train address'),
const SizedBox(height: 30),

Obx(() => Text(ble.status.value, style: TextStyle(fontSize: 20,
fontWeight: FontWeight.bold, color: Colors.green))),
const SizedBox(height: 30),

const SizedBox(height: 30),
ElevatedButton(onPressed:() { ble.scan('ESP32');},
child: const Text('connect to esp32')),
]));}}
///// end connect.dart
///// start app.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import './ble.dart';

TextStyle myStyle = TextStyle(fontSize: 20,
  fontWeight: .bold,
  color: Colors.green);

class App extends StatefulWidget {
App({super.key});
@override State<App> createState() => _App();}

class _App extends State<App> {

final Ble ble = Get.put(Ble());
bool train1Direction = false;
bool train2Direction = false;
bool train3Direction = false;
double train1Speed = 0.0;
double train2Speed = 0.0;
double train3Speed = 0.0;

@override Widget build(BuildContext context){
return Container(width:600, height:800, child: Row(
mainAxisAlignment: .center, children:[

SizedBox(width:40),

// train1 column, (address, slider, direction)
Column(children:[
Text('train 1:'),
Obx(() => Text(ble.train1Address.value, style: myStyle)),
SizedBox(height:40),
//slider
SizedBox(height: 300, child: RotatedBox(
  quarterTurns: 3,
  child: Slider(
    value: train1Speed,
    min: 0, max: 100, divisions: 20,
    label: train1Speed.round().toString(),
    onChanged: (double value) {
      setState(() {
              train1Speed = value;});},
    onChangeEnd: (double finalValue){
      int speed;
      speed = (train1Direction) ? finalValue.round() : finalValue.round() + 128;
      ble.send(ble.train1Address.value + ' 63 ' + speed.toString() + ' ');},
    ),),),
SizedBox(height:40),
Text('direction'),
Switch(value: train1Direction,
  onChanged: (bool newValue) {
    setState(() {
      train1Direction = newValue;
        });},),
]), // train1 column

SizedBox(width:50),

// train2 column, (address, slider, direction)
Column(children:[
Text('train 2:'),
Obx(() => Text(ble.train2Address.value, style: myStyle)),
SizedBox(height:40),
//slider
SizedBox(height: 300, child: RotatedBox(
  quarterTurns: 3,
  child: Slider(
    value: train2Speed,
    min: 0, max: 100, divisions: 20,
    label: train2Speed.round().toString(),
    onChanged: (double value) {
      setState(() {
              train2Speed = value;});},
    onChangeEnd: (double finalValue){
      int speed;
      speed = (train2Direction) ? finalValue.round() : finalValue.round() + 128;
      ble.send(ble.train2Address.value + ' 63 ' + speed.toString() + ' ');},
    ),),),
SizedBox(height:40),
Text('direction'),
Switch(value: train2Direction,
  onChanged: (bool newValue) {
    setState(() {
      train2Direction = newValue;
        });},),
]), // train2 column

SizedBox(width: 50),
// train3 column, (address, slider, direction)
Column(children:[
Text('train 3:'),
Obx(() => Text(ble.train3Address.value, style: myStyle)),
SizedBox(height:40),
//slider
SizedBox(height: 300, child: RotatedBox(
  quarterTurns: 3,
  child: Slider(
    value: train3Speed,
    min: 0, max: 100, divisions: 20,
    label: train3Speed.round().toString(),
    onChanged: (double value) {
      setState(() {
              train3Speed = value;});},
    onChangeEnd: (double finalValue){
      int speed;
      speed = (train3Direction) ? finalValue.round() : finalValue.round() + 128;
      ble.send(ble.train3Address.value + ' 63 ' + speed.toString() + ' ');},
    ),),),
SizedBox(height:40),
Text('direction'),
Switch(value: train3Direction,
  onChanged: (bool newValue) {
    setState(() {
      train3Direction = newValue;
        });},),
]), // train3 column

]));}}
///// end app.dart
///// start settings.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import './ble.dart';
import './globals.dart';

import 'package:flutter/material.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _Settings();
}

class _Settings extends State<Settings> {
  final Ble ble = Get.put(Ble());
  // Initialize controllers with existing/default settings
  late final TextEditingController _train1Controller;
  late final TextEditingController _train2Controller;
  late final TextEditingController _train3Controller;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _train1Controller = TextEditingController(text: '20');
    _train2Controller = TextEditingController(text: '14');
    _train3Controller = TextEditingController(text: '15');
  }

  @override
  void dispose() {
    // Always dispose controllers to prevent memory leaks
    _train1Controller.dispose();
    _train2Controller.dispose();
    _train3Controller.dispose();
    super.dispose();
  }

  void _saveSettings() {
    // Unfocus keyboard
    FocusScope.of(context).unfocus();

    // Retrieve values
    String train1 = _train1Controller.text.trim();
    String train2 = _train2Controller.text.trim();
    String train3 = _train3Controller.text.trim();

    ble.saveAddresses(train1, train2, train3);

rootScaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text('Addresses saved!'),
      ),
    );
  }

@override Widget build(BuildContext context) {

return ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Section 1: Standard Full-Width Text Fields
          Text('Train addresses:', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _train1Controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Train1 address:',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.train),
            ),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _train2Controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Train2 address:',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.train),
            ),
          ),

          const SizedBox(height: 30),
          TextField(
            controller: _train3Controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Train3 address:',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.train),
            ),
          ),

const SizedBox(height:30),
          OutlinedButton(
            onPressed: _saveSettings,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),

        ],
    );
  }
}

///// end settings.dart
/////////////////////////////////////////
/////////////////////////////////////////
start of zephyr source code
##### start prj.conf
CONFIG_PULSE_IO=y
# Enable Bluetooth and Peripheral role
CONFIG_BT=y
CONFIG_BT_PERIPHERAL=y
CONFIG_BT_DEVICE_NAME="ESP32_Zephyr_BLE"

# Enable logging over serial console
CONFIG_LOG=y
CONFIG_PRINTK=y
##### end prj.conf

cmake_minimum_required(VERSION 3.20.0)
find_package(Zephyr REQUIRED HINTS _DOLLAR_SIGN_ENV{ZEPHYR_BASE})
project(esp32_pulseio)
target_sources(app PRIVATE src/main.c)

///// app.overlay
#include <zephyr/dt-bindings/pinctrl/esp32s3-pinctrl.h>

&pinctrl {
	rmt_default: rmt_default {
		group1 {
			pinmux = <RMT_OUT0_GPIO18>;
		};
	};
};

&rmt {
	status = "okay";
	pinctrl-0 = <&rmt_default>;
	pinctrl-names = "default";
};

&cpu0 {
  xtal-freq = <DT_FREQ_M(40)>;
};

&cpu1 {
  xtal-freq = <DT_FREQ_M(40)>;
};
////// start main.c
/*
dcc demo using zephyr pulse io on esp32s3

compiling for my own setup:

assume current directory ~/Projects/appzep/example-application

source ~/Projects/zephyrproject/.venv/bin/activate
/usr/bin/west build -p always -b esp32s3_devkitc/esp32s3/procpu appdcc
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
  msg_buf[offset + len] = '_BACKTICK_0';
 //printk("received: %s_BACKTICK_n", msg_buf);

 char *token = strtok(msg_buf, " ");

 while (token != NULL && count < 5) {
   words[count] = token;
   count++;
   token = strtok(NULL, " ");}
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
		return;}}

static void disconnected(struct bt_conn *conn, uint8_t reason)
{ int err;
	printk("Disconnected (reason 0x%02x)", reason);
	err = bt_le_adv_start(BT_LE_ADV_CONN_FAST_1, ad, ARRAY_SIZE(ad), sd, ARRAY_SIZE(sd));
	if (err) {
		printk("Advertising failed to start (err %d)", err);
		return;}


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

	err = bt_le_adv_start(BT_LE_ADV_CONN_FAST_1, ad, ARRAY_SIZE(ad), sd, ARRAY_SIZE(sd));
	if (err) {
		printk("Advertising failed to start (err %d)", err);
		return 0;}
	return 0;}

#endif
///// end ble.h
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
  printk("RMT Pulse IO device not ready");
  return -ENODEV;}

 /* 1. Reserve RMT channel 0 */
 ret = pulse_io_channel_get(rmt_dev, 0, &chan);
 if (ret < 0) {
   printk("Failed to get channel (%d)", ret);
   return ret;}

/* 2. Configure channel for arbitrary {level, duration} symbols at 1 MHz (1 tick = 1 us) */
 struct pulse_io_config cfg = {
   .mode = PULSE_IO_MODE_SYMBOL,
   .dir = PULSE_IO_DIR_TX,
   .resolution_hz = 1000000,};

  ret = pulse_io_channel_configure(rmt_dev, chan, &cfg);
    if (ret < 0) {
	  printk("Failed to configure channel (%d)", ret);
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
  for (int i = 0; i < 10; i++) { ret = pulse_io_transmit_sync(rmt_dev, chan, &req4, K_MSEC(100));
  if (ret < 0) {
    printk("Transmit failed  (%d)", ret);}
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
			printk("Transmit idle failed  (%d)", ret);}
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



''',
themeType: ThemeType.dark,
language: Languages.all,
autoDetection: true,

));}}

///// end source.dart

