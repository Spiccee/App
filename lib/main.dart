import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

void main() => runApp(RoomSoundControlApp());

class RoomSoundControlApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xeno verse',
      theme: ThemeData.dark(),
      home: SoundControlScreen(),
    );
  }
}

class SoundControlScreen extends StatefulWidget {
  @override
  _SoundControlScreenState createState() => _SoundControlScreenState();
}

class _SoundControlScreenState extends State<SoundControlScreen> {
  BluetoothConnection? connection;
  bool isConnected = false;

  Map<String, bool> speakerStates = {
    'FL': false,
    'FR': false,
    'RL': false,
    'RR': false,
    'SUB': false,
    'AMP': false,
  };

  double masterVolume = 50;

  Future<void> connectToBluetooth() async {
    try {
      BluetoothDevice device = (await FlutterBluetoothSerial.instance.getBondedDevices())
          .firstWhere((d) => d.name == 'HC-05');
      BluetoothConnection newConnection = await BluetoothConnection.toAddress(device.address);
      setState(() {
        connection = newConnection;
        isConnected = true;
      });
    } catch (e) {
      print('Error: $e');
      setState(() => isConnected = false);
    }
  }

  void toggleSpeaker(String key) {
    if (!isConnected || connection == null) return;
    setState(() => speakerStates[key] = !speakerStates[key]!);
    String cmd = '${key}_${speakerStates[key]! ? "ON" : "OFF"}';
    connection!.output.add(Uint8List.fromList('$cmd\n'.codeUnits));
  }

  void sendVolume() {
    if (!isConnected || connection == null) return;
    String cmd = 'AMP_VOL_${masterVolume.toInt()}';
    connection!.output.add(Uint8List.fromList('$cmd\n'.codeUnits));
  }

  @override
  void dispose() {
    connection?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Xeno verse"),
        actions: [
          IconButton(
            icon: Icon(Icons.bluetooth),
            onPressed: connectToBluetooth,
          ),
        ],
      ),
      body: Column(
        children: [
          Wrap(
            spacing: 12,
            children: speakerStates.keys.map((key) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: speakerStates[key]! ? Colors.green : Colors.grey,
                ),
                onPressed: () => toggleSpeaker(key),
                child: Text(key),
              );
            }).toList(),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Text("Master Volume: ${masterVolume.toInt()}"),
                Slider(
                  value: masterVolume,
                  min: 0,
                  max: 100,
                  onChanged: (val) {
                    setState(() => masterVolume = val);
                    sendVolume();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
