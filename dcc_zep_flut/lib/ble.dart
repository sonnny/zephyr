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