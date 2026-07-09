import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Importação do seu gerenciador de patentes
import 'package:run_wars/models/profile_manager.dart'; 

const Color kBackgroundColor = Color(0xFF070B13);
const Color kSecondaryBackgroundColor = Color(0xFF111A38);
const Color kNeonBlue = Color(0xFF00D4FF);
const Color kNeonPink = Color(0xFFFF007F);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFB0BEC5);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _xpTotal = 12450; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarXpLocal();
  }

  Future<void> _carregarXpLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey('meu_xp_total')) {
        setState(() {
          _xpTotal = prefs.getInt('meu_xp_total') ?? 12450;
        });
      }
    } catch (e) {
      debugPrint("Erro ao carregar XP no perfil: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _calcularNivelEProgresso(int xp) {
    int nivel = 1;
    int xpAcumuladoNoNivelAnterior = 0;

    while (xp >= xpAcumuladoNoNivelAnterior + (nivel * 5000)) {
      xpAcumuladoNoNivelAnterior += nivel * 5000;
      nivel++;
    }

    int xpNecessarioParaProximoNivel = nivel * 5000;
    int xpGanhoNesteNivel = xp - xpAcumuladoNoNivelAnterior;
    double porcentagemProgresso = xpGanhoNesteNivel / xpNecessarioParaProximoNivel;

    // A lógica de patente agora vem do nosso ProfileManager
    String patente = ProfileManager.obterPatente(nivel);

    return {
      'nivel': nivel,
      'xpNivelAtual': xpGanhoNesteNivel,
      'xpNecessario': xpNecessarioParaProximoNivel,
      'progresso': porcentagemProgresso > 1.0 ? 1.0 : porcentagemProgresso,
      'patente': patente,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: kBackgroundColor,
        body: Center(child: CircularProgressIndicator(color: kNeonBlue)),
      );
    }

    final infoProgresso = _calcularNivelEProgresso(_xpTotal);
    final int nivel = infoProgresso['nivel'];
    final double progresso = infoProgresso['progresso'];
    final String patente = infoProgresso['patente'];
    final int xpNivelAtual = infoProgresso['xpNivelAtual'];
    final int xpNecessario = infoProgresso['xpNecessario'];

    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kBackgroundColor, kSecondaryBackgroundColor],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: kNeonBlue),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "OPERATOR PROFILE",
                      style: TextStyle(
                        color: kWhite,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 30),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: kNeonPink, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: kNeonPink.withOpacity(0.4),
                        blurRadius: 25,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text("🤖", style: TextStyle(fontSize: 60)),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "OPERADOR_DANIEL",
                  style: TextStyle(
                    color: kWhite,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  patente.toUpperCase(),
                  style: const TextStyle(
                    color: kNeonBlue,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: kSecondaryBackgroundColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kNeonBlue.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "NÍVEL $nivel",
                            style: const TextStyle(
                              color: kWhite,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "$xpNivelAtual / $xpNecessario XP",
                            style: const TextStyle(
                              color: kLightGray,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Stack(
                        children: [
                          Container(
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return Container(
                                height: 12,
                                width: constraints.maxWidth * progresso,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  gradient: const LinearGradient(
                                    colors: [kNeonBlue, kNeonPink],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: kNeonBlue.withOpacity(0.6),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "ESTATÍSTICAS DE COMBATE",
                    style: TextStyle(
                      color: kLightGray,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                _buildStatCard("XP ACUMULADO", "$_xpTotal XP", Icons.bolt),
                _buildStatCard("DISTÂNCIA TOTAL", "42.8 KM", Icons.directions_run),
                _buildStatCard("SETORES INVADIDOS", "14", Icons.grid_view),
                _buildStatCard("ZONAS SOB CONTROLE", "3", Icons.shield),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      decoration: BoxDecoration(
        color: kSecondaryBackgroundColor.withOpacity(0.6),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: kNeonBlue, size: 24),
          const SizedBox(width: 15),
          Text(
            title,
            style: const TextStyle(color: kLightGray, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(color: kWhite, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}