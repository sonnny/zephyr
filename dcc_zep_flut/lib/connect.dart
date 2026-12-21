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


