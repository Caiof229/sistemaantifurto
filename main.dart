import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

void main() => runApp(const MaterialApp(home: AntiTheftSystem()));

class AntiTheftSystem extends StatefulWidget {
  const AntiTheftSystem({super.key});

  @override
  State<AntiTheftSystem> createState() => _AntiTheftSystemState();
}

class _AntiTheftSystemState extends State<AntiTheftSystem> {
  bool _isArmed = false; // Estado do alarme
  DateTime? _lastAlertTime;
  List<String> _eventLogs = []; // Registro de horários
  
  final Duration _cooldown = const Duration(seconds: 10);

  void _triggerAlarm() async {
    final now = DateTime.now();

    // Regra de 10 segundos para evitar spam
    if (_lastAlertTime == null || now.difference(_lastAlertTime!) >= _cooldown) {
      _lastAlertTime = now;
      
      String formattedTime = "${now.hour}:${now.minute}:${now.second}";
      
      setState(() {
        _eventLogs.insert(0, "🚨 Movimento detectado às $formattedTime");
      });

      // 1. Vibrar o dispositivo (Funciona em Android/iOS reais)
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 1000, amplitude: 255);
      }

      // 2. Aqui entraria o código de notificação local que criamos antes
      print("NOTIFICAÇÃO ENVIADA: Alarme disparado!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isArmed ? Colors.blueGrey[900] : Colors.white,
      appBar: AppBar(
        title: const Text("🛡️ Anti-Furto Pro"),
        backgroundColor: _isArmed ? Colors.redAccent : Colors.blue,
      ),
      body: MouseRegion(
        onHover: (event) {
          // Só dispara se o sistema estiver ARMADO e o movimento for brusco
          if (_isArmed && event.delta.distance > 50) {
            _triggerAlarm();
          }
        },
        child: Column(
          children: [
            const SizedBox(height: 40),
            // Botão de Armar/Desarmar
            Center(
              child: GestureDetector(
                onTap: () => setState(() => _isArmed = !_isArmed),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: _isArmed ? Colors.red : Colors.green,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 10, spreadRadius: 2)
                    ],
                  ),
                  child: Icon(
                    _isArmed ? Icons.lock : Icons.lock_open,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _isArmed ? "SISTEMA ARMADO" : "SISTEMA DESARMADO",
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold,
                color: _isArmed ? Colors.red : Colors.green
              ),
            ),
            const Divider(height: 40),
            const Text("HISTÓRICO DE EVENTOS", style: TextStyle(fontWeight: FontWeight.bold)),
            // Lista de registros de horários
            Expanded(
              child: ListView.builder(
                itemCount: _eventLogs.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: const Icon(Icons.history, color: Colors.orange),
                    title: Text(_eventLogs[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
