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

