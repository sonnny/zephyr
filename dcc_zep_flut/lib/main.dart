///// start main.dart
import 'package:material_ui/material_ui.dart';
import './connect.dart';
import './app.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
MyApp({super.key});
@override Widget build(BuildContext context) {
return MaterialApp(home: Home());}}

class Home extends StatefulWidget {
Home({super.key});
@override State<Home> createState() => _Home();}

class _Home extends State<Home> {
int selectedIndex = 0;

static List<Widget> widgetOptions = <Widget>[
Connect(),
App(),
Connect()];

void onItemTapped(int index){
setState((){ selectedIndex = index; });}

@override Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('dcc multi train demo')),

body: Center(child: widgetOptions.elementAt(selectedIndex)),

bottomNavigationBar: BottomNavigationBar(
items: const <BottomNavigationBarItem>[

BottomNavigationBarItem(icon: Icon(Icons.bluetooth),
label: 'connect'),

BottomNavigationBarItem(icon: Icon(Icons.train),
label: 'train'),

BottomNavigationBarItem(icon: Icon(Icons.bluetooth),
label: 'connect')],

currentIndex: selectedIndex,
selectedItemColor: Colors.blue[800],
onTap: onItemTapped)

);}}
///// end main.dart