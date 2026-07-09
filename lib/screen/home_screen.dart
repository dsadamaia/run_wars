import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'run_tracking_screen.dart'; 
import 'war_mode_screen.dart';
import 'profile_screen.dart';
import 'ranking_screen.dart';
import 'settings_screen.dart';

const Color kBackgroundColor = Color(0xFF070B13);
const Color kSecondaryBackgroundColor = Color(0xFF111A38);
const Color kNeonBlue = Color(0xFF00D4FF);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFB0BEC5);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  String selectedMode = "—"; 
  int meuXPTotal = 12450;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarProgresso();
  }

  // 📥 Carrega o XP salvo localmente
  Future<void> _carregarProgresso() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey('meu_xp_total')) {
        setState(() {
          meuXPTotal = prefs.getInt('meu_xp_total') ?? 12450;
        });
      }
      _sincronizarComNuvem();
    } catch (e) {
      debugPrint("Erro ao carregar dados locais: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 🔄 Busca o valor mais atualizado do Firebase
  Future<void> _sincronizarComNuvem() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc('jogador_local')
          .get();

      if (doc.exists && doc.data() != null) {
        final dados = doc.data() as Map<String, dynamic>;
        if (dados.containsKey('xp')) {
          int xpNuvem = dados['xp'] as int;
          if (xpNuvem > meuXPTotal) {
            setState(() => meuXPTotal = xpNuvem);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setInt('meu_xp_total', xpNuvem);
          }
        }
      }
    } catch (e) {
      debugPrint("Firebase em cache ou offline. Usando dados locais.");
    }
  }

  // 💾 Salva o XP localmente e faz o upload para o Firestore
  Future<void> _salvarProgresso(int novoXp) async {
    setState(() => meuXPTotal = novoXp);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('meu_xp_total', novoXp);

      await FirebaseFirestore.instance
          .collection('users')
          .doc('jogador_local')
          .set({'xp': novoXp, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Erro ao sincronizar salvamento na nuvem: $e");
    }
  }

  // 🧭 Gerenciador central de navegação da barra inferior
  void onTap(int index) async {
    setState(() {
      selectedIndex = index;
    });

    // Se clicar na aba Ranking (ícone de Troféu)
    if (index == 1) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RankingScreen()),
      );
      setState(() => selectedIndex = 0); 
    }

    // Se clicar na aba Perfil (ícone de Boneco)
    if (index == 2) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
      _carregarProgresso(); 
      setState(() => selectedIndex = 0);
    }

    // Se clicar na aba Configurações (ícone de Engrenagem)
    if (index == 3) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
      );
      _carregarProgresso(); 
      setState(() => selectedIndex = 0);
    }
  }

  Future<void> openGameModes() async {
    final result = await showModalBottomSheet(
      context: context,
      backgroundColor: kSecondaryBackgroundColor,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "ESCOLHA SEU MODO",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: kWhite,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, "run"),
                child: const Text("🏃‍♂️ RUN MODE"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, "war"),
                child: const Text("⚔️ WAR MODE"),
              ),
            ],
          ),
        );
      },
    );

    if (result == "run") {
      setState(() => selectedMode = "RUN MODE");
      
      final int? xpRecebido = await Navigator.push<int>(
        context,
        MaterialPageRoute(builder: (_) => const RunTrackingScreen()),
      );

      if (xpRecebido != null && xpRecebido > 0) {
        _salvarProgresso(meuXPTotal + xpRecebido);
      }
    }

    if (result == "war") {
      setState(() => selectedMode = "WAR MODE");
      
      final int? xpGuerraRecebido = await Navigator.push<int>(
        context,
        MaterialPageRoute(builder: (_) => const WarModeScreen()),
      );

      if (xpGuerraRecebido != null && xpGuerraRecebido > 0) {
        _salvarProgresso(meuXPTotal + xpGuerraRecebido);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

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
          child: _isLoading 
            ? const Center(child: CircularProgressIndicator(color: kNeonBlue))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          decoration: BoxDecoration(
                            color: kSecondaryBackgroundColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: kNeonBlue.withOpacity(0.5), width: 1),
                            boxShadow: [
                              BoxShadow(
                                color: kNeonBlue.withOpacity(0.1),
                                blurRadius: 10,
                              )
                            ]
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.bolt, color: kNeonBlue, size: 20),
                              const SizedBox(width: 5),
                              Text(
                                "$meuXPTotal XP",
                                style: const TextStyle(
                                  color: kWhite,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: kNeonBlue.withOpacity(0.4),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        "🌎",
                        style: TextStyle(fontSize: 70),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    "RUN WARS",
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: kWhite,
                      letterSpacing: 4,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Corra • Conquiste • Domine",
                    style: TextStyle(
                      color: kLightGray,
                      fontSize: 18,
                      letterSpacing: 1.5,
                    ),
                  ),

                  const SizedBox(height: 40),

                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                    decoration: BoxDecoration(
                      color: kSecondaryBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kNeonBlue, width: 2),
                    ),
                    child: Text(
                      "Modo selecionado: $selectedMode",
                      style: const TextStyle(
                        color: kWhite,
                        fontSize: 18,
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),

                  Container(
                    width: width * 0.85,
                    height: 65,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: kNeonBlue,
                      boxShadow: [
                        BoxShadow(
                          color: kNeonBlue.withOpacity(0.7),
                          blurRadius: 25,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: openGameModes,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        "INICIAR MISSÃO",
                        style: TextStyle(
                          color: kBackgroundColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),
                ],
              ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: kSecondaryBackgroundColor,
          border: Border(top: BorderSide(color: Colors.white12, width: 1)),
        ),
        child: BottomNavigationBar(
          backgroundColor: kSecondaryBackgroundColor,
          currentIndex: selectedIndex,
          onTap: onTap,
          selectedItemColor: kNeonBlue,
          unselectedItemColor: kLightGray,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.map), label: "Mapa"),
            BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: "Ranking"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Configurações"),
          ],
        ),
      ),
    );
  }
}