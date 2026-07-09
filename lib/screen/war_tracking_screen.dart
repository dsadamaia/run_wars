import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

const Color kBackgroundColor = Color(0xFF070B13);
const Color kSecondaryBackgroundColor = Color(0xFF111A38);
const Color kNeonBlue = Color(0xFF00D4FF);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFB0BEC5);

class WarTrackingScreen extends StatefulWidget {
  const WarTrackingScreen({super.key});

  @override
  State<WarTrackingScreen> createState() => _WarTrackingScreenState();
}

class _WarTrackingScreenState extends State<WarTrackingScreen> {
  Position? _lastPosition;
  double _distance = 0.0;
  double _speed = 0.0;
  Duration _time = Duration.zero;
  Timer? _timer;
  StreamSubscription<Position>? _gpsStream;
  bool _isRunning = true;

  // Lógica de Territórios Dinâmicos por GPS
  String _currentTerritory = "Escaneando...";
  String _warStatus = "Localizando";
  int _warXp = 0;

  // ANTI‑CHEAT PARA O MODO GUERRA
  bool _isSuspicious = false;
  String _suspiciousReason = "";

  static const double maxAllowedSpeedKmH = 25.0;   // Velocidade máxima humana
  static const double maxTeleportMeters = 200.0;   // Saltos bizarros de GPS

  @override
  void initState() {
    super.initState();
    _startWarRun();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _gpsStream?.cancel();
    super.dispose();
  }

  Future<void> _startWarRun() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isRunning) {
        setState(() {
          _time += const Duration(seconds: 1);
        });
      }
    });

    _gpsStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 1,
      ),
    ).listen((Position pos) {
      if (_isRunning) {
        double speedKmH = pos.speed * 3.6;

        if (_lastPosition != null) {
          double meters = Geolocator.distanceBetween(
            _lastPosition!.latitude,
            _lastPosition!.longitude,
            pos.latitude,
            pos.longitude,
          );

          // Se o jogador voltou a correr normalmente, limpa o aviso
          if (_isSuspicious && speedKmH < 12 && meters < 50) {
            setState(() {
              _isSuspicious = false;
              _suspiciousReason = "";
            });
          }

          // Ativação das diretrizes do Anti-Cheat
          if (speedKmH > maxAllowedSpeedKmH) {
            setState(() {
              _isSuspicious = true;
              _suspiciousReason = "Veículo detectado (${speedKmH.toStringAsFixed(1)} km/h)";
            });
          } else if (meters > maxTeleportMeters) {
            setState(() {
              _isSuspicious = true;
              _suspiciousReason = "Teleporte de coordenadas (${meters.toStringAsFixed(1)} m)";
            });
          }

          // Só computa distância se NÃO estiver sob suspeita
          if (!_isSuspicious && meters < 25) {
            setState(() {
              _distance += meters;
              _speed = speedKmH;
            });
          } else {
            setState(() {
              _speed = speedKmH;
            });
          }
        } else {
          setState(() {
            _speed = speedKmH;
          });
        }
        
        _updateWarGrid(pos);
      }

      _lastPosition = pos;
    });
  }

  void _updateWarGrid(Position pos) {
    if (_isSuspicious) {
      setState(() {
        _currentTerritory = "⚠️ SETOR BLOQUEADO";
        _warStatus = "🚫 INFRAÇÃO DETECTADA";
      });
      return;
    }

    int latIndex = (pos.latitude * 1000).abs().floor();
    int lngIndex = (pos.longitude * 1000).abs().floor();

    setState(() {
      _currentTerritory = "SECTOR-$latIndex-$lngIndex";
      
      if (_time.inSeconds < 15) {
        _warStatus = "🛰️ ESCANEANDO INIMIGOS";
      } else if (_time.inSeconds < 45) {
        _warStatus = "⚔️ INVASÃO EM ANDAMENTO";
        if (_time.inSeconds % 10 == 0) {
          _warXp += 2; 
        }
      } else {
        _warStatus = "👑 TERRITÓRIO DOMINADO";
        if (_time.inSeconds % 15 == 0) {
          _warXp += 5;
        }
      }
    });
  }

  String _formatDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}";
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
                    "WAR MODE",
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
                _isSuspicious ? "⚠️ TRAPAÇA DETECTADA" : "⚔️ GUERRA ATIVA",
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
                  fontSize: 50,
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
                  _metric("TEMPO", _formatDuration(_time)),
                  _metric("TERRITÓRIO", _currentTerritory),
                  _metric("VELOCIDADE", "${_speed.toStringAsFixed(1)} km/h"),
                ],
              ),
              
              const SizedBox(height: 10),
              
              _metric("XP GUERRA", "$_warXp XP"),

              _divider(),

              _sectionTitle("STATUS DE GUERRA"),
              Text(
                _warStatus,
                style: TextStyle(
                  color: _isSuspicious ? Colors.orangeAccent : kWhite,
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
                        if (_isSuspicious) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("⚠️ Conquista anulada! O Anti-Cheat bloqueou seu XP de guerra."),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                          Navigator.pop(context, 0);
                          return;
                        }

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("🛡️ Operação finalizada! Saldo de +$_warXp XP enviado para a central."),
                            backgroundColor: kNeonBlue,
                          ),
                        );
                        
                        Navigator.pop(context, _warXp);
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
            fontSize: 16,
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