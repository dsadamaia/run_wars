import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

const Color kBackgroundColor = Color(0xFF070B13);
const Color kSecondaryBackgroundColor = Color(0xFF111A38);
const Color kNeonBlue = Color(0xFF00D4FF);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFB0BEC5);

class RunTrackingScreen extends StatefulWidget {
  const RunTrackingScreen({super.key});

  @override
  State<RunTrackingScreen> createState() => _RunTrackingScreenState();
}

class _RunTrackingScreenState extends State<RunTrackingScreen> {
  Position? _lastPosition;
  double _distance = 0.0;
  double _speed = 0.0;
  Duration _time = Duration.zero;
  Timer? _timer;
  StreamSubscription<Position>? _gpsStream;
  bool _isRunning = true;

  // ANTI‑CHEAT
  bool _isSuspicious = false;
  String _suspiciousReason = "";

  static const double maxAllowedSpeedKmH = 25.0;   // acima disso = suspeito
  static const double maxTeleportMeters = 200.0;   // salto grande = suspeito

  @override
  void initState() {
    super.initState();
    _startRun();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _gpsStream?.cancel();
    super.dispose();
  }

  Future<void> _startRun() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isRunning) {
        setState(() => _time += const Duration(seconds: 1));
      }
    });

    _gpsStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 1,
      ),
    ).listen((Position pos) {
      if (_lastPosition != null && _isRunning) {
        double meters = Geolocator.distanceBetween(
          _lastPosition!.latitude,
          _lastPosition!.longitude,
          pos.latitude,
          pos.longitude,
        );

        double speedKmH = pos.speed * 3.6;

        // reset suspeita se voltar ao normal
        if (_isSuspicious && speedKmH < 10 && meters < 50) {
          setState(() {
            _isSuspicious = false;
            _suspiciousReason = "";
          });
        }

        // regras de suspeita
        if (speedKmH > maxAllowedSpeedKmH) {
          setState(() {
            _isSuspicious = true;
            _suspiciousReason =
                "Velocidade suspeita (${speedKmH.toStringAsFixed(1)} km/h)";
          });
        } else if (meters > maxTeleportMeters) {
          setState(() {
            _isSuspicious = true;
            _suspiciousReason =
                "Teleporte detectado (${meters.toStringAsFixed(1)} m)";
          });
        }

        // só soma distância se NÃO estiver suspeito
        if (!_isSuspicious && meters < 25) {
          setState(() {
            _distance += meters;
            _speed = speedKmH;
          });
        } else {
          // mesmo suspeito, ainda atualiza velocidade para exibir
          setState(() {
            _speed = speedKmH;
          });
        }
      }

      _lastPosition = pos;
    });
  }

  String _formatDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}";
  }

  String get pace {
    if (_distance == 0) return "0:00";
    double paceSeconds = _time.inSeconds / (_distance / 1000);
    int min = (paceSeconds ~/ 60);
    int sec = (paceSeconds % 60).toInt();
    return "$min:${sec.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: kNeonBlue),
                    onPressed: () => Navigator.pop(context, 0),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "SOLO RUN",
                    style: TextStyle(
                      color: kWhite,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Text(
                _isSuspicious ? "⚠️ MOVIMENTO SUSPEITO" : "🟢 GPS ONLINE",
                style: TextStyle(
                  color: _isSuspicious ? Colors.orangeAccent : kNeonBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (_isSuspicious && _suspiciousReason.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  _suspiciousReason,
                  style: const TextStyle(
                    color: Colors.orangeAccent,
                    fontSize: 14,
                  ),
                ),
              ],

              const SizedBox(height: 20),

              Text(
                "${(_distance / 1000).toStringAsFixed(2)} KM",
                style: const TextStyle(
                  color: kNeonBlue,
                  fontSize: 60,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(color: kNeonBlue, blurRadius: 25),
                  ],
                ),
              ),

              _divider(),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _metric("PACE", pace),
                  _metric("TEMPO", _formatDuration(_time)),
                  _metric("VELOCIDADE", "${_speed.toStringAsFixed(1)} km/h"),
                ],
              ),

              _divider(),

              _sectionTitle("MISSÃO ATIVA"),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kSecondaryBackgroundColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("✓ Rua da Lama",
                        style: TextStyle(color: kWhite, fontSize: 18)),
                    SizedBox(height: 5),
                    Text("□ Av. Rio Branco",
                        style: TextStyle(color: kWhite, fontSize: 18)),
                    SizedBox(height: 15),
                    Text("Progresso: 65%", style: TextStyle(color: kLightGray)),
                  ],
                ),
              ),

              _divider(),

              _sectionTitle("STATUS"),
              Text(
                _isRunning
                    ? (_isSuspicious ? "🚫 CORRIDA INVALIDA" : "🏃 CORRENDO")
                    : "⏸️ PAUSADO",
                style: const TextStyle(
                  color: kWhite,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() => _isRunning = !_isRunning);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orangeAccent,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: Text(
                        _isRunning ? "PAUSAR" : "CONTINUAR",
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // 1. Se o Anti-Cheat pegou trapaça, barra o ganho de XP
                        if (_isSuspicious) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("⚠️ Corrida inválida detectada pelo Anti-Cheat! 0 XP ganho."),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                          Navigator.pop(context, 0); // Fecha retornando 0 de XP
                          return;
                        }

                        // 2. Calcula o XP ganho de forma legítima (Exemplo: 10 XP a cada 100 metros)
                        int xpGanhado = ((_distance / 100) * 10).toInt();

                        // 3. Alerta visual de sucesso para o usuário
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("🎉 Corrida Finalizada! Você faturou +$xpGanhado XP!"),
                            backgroundColor: kNeonBlue,
                          ),
                        );

                        // 4. Retorna para a home enviando o XP calculado
                        Navigator.pop(context, xpGanhado);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: const Text(
                        "FINALIZAR",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: kLightGray)),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: kWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      height: 2,
      color: Colors.white12,
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: kWhite,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}