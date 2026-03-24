import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(home: CarControlScreen(), debugShowCheckedModeBanner: false));
}

class CarControlScreen extends StatefulWidget {
  const CarControlScreen({super.key});
  @override
  State<CarControlScreen> createState() => _CarControlScreenState();
}

class _CarControlScreenState extends State<CarControlScreen> {
  BluetoothConnection? connection;
  bool isConnected = false;
  String status = "Desconectado";

  void connect() async {
    await [Permission.bluetoothConnect, Permission.bluetoothScan, Permission.location].request();
    setState(() => status = "Buscando carrito...");
    try {
      List<BluetoothDevice> devices = await FlutterBluetoothSerial.instance.getBondedDevices();
      BluetoothDevice esp32 = devices.firstWhere((d) => d.name == "ESP32-BT-ZeasEQ");
      connection = await BluetoothConnection.toAddress(esp32.address);
      setState(() { isConnected = true; status = "Conectado al Carrito"; });
    } catch (e) {
      setState(() => status = "Error: No encontrado");
    }
  }

  void send(String command) {
    if (connection != null && connection!.isConnected) {
      connection!.output.add(utf8.encode(command));
    }
  }

  // Widget para crear botones de dirección
  Widget controlButton(IconData icon, String cmd, Color color) {
    return GestureDetector(
      onTapDown: (_) => send(cmd),      // Al presionar envía el comando
      onTapUp: (_) => send("0"),        // Al soltar se detiene
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: color.withOpacity(0.8), shape: BoxShape.circle),
        child: Icon(icon, size: 50, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5), // Color tipo Violet Evergarden
      appBar: AppBar(title: const Text("Violet Car Control"), backgroundColor: Colors.deepPurple[200]),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(status, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (!isConnected) 
            ElevatedButton(onPressed: connect, child: const Text("Vincular Carrito"))
          else
            Column(
              children: [
                controlButton(Icons.arrow_upward, "1", Colors.deepPurple),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    controlButton(Icons.arrow_back, "4", Colors.deepPurple),
                    const SizedBox(width: 80), // Espacio central
                    controlButton(Icons.arrow_forward, "3", Colors.deepPurple),
                  ],
                ),
                const SizedBox(height: 20),
                controlButton(Icons.arrow_downward, "2", Colors.deepPurple),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () => send("0"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red[300]),
                  child: const Text("STOP EMERGENCIA", style: TextStyle(color: Colors.white)),
                )
              ],
            ),
        ],
      ),
    );
  }
}