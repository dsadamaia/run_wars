import 'package:flutter/material.dart';
import 'package:run_wars/screen/war_tracking_screen.dart';

const Color kBackgroundColor = Color(0xFF070B13);
const Color kSecondaryBackgroundColor = Color(0xFF111A38);
const Color kNeonBlue = Color(0xFF00D4FF);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFB0BEC5);

class WarModeScreen extends StatelessWidget {
  const WarModeScreen({super.key});

  Widget infoCard(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: kSecondaryBackgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        leading: Icon(icon, color: kNeonBlue),
        title: Text(
          title,
          style: const TextStyle(color: kWhite),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            color: kNeonBlue,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              kBackgroundColor,
              kSecondaryBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: kNeonBlue),
                      onPressed: () => Navigator.pop(context, 0), // Retorna 0 caso apenas volte sem jogar
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "TERRITORY WAR",
                      style: TextStyle(
                        color: kWhite,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: kSecondaryBackgroundColor,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        "🌎 TERRITÓRIOS",
                        style: TextStyle(
                          color: kWhite,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 15),
                      Text(
                        "3",
                        style: TextStyle(
                          color: kNeonBlue,
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                Expanded(
                  child: ListView(
                    children: [
                      infoCard("Ranking Local", "#12", Icons.emoji_events),
                      infoCard("Sequência", "5 dias", Icons.local_fire_department),
                      infoCard("Próximo Alvo", "Centro", Icons.location_city),
                      infoCard("Territórios Dominados", "3", Icons.public),
                    ],
                  ),
                ),

                // 🔥 BOTÃO DE PONTE FLUXO DE XP COMPLETO
                SizedBox(
                  width: double.infinity,
                  height: 65,
                  child: ElevatedButton(
                    onPressed: () async {
                      // 1. Aguarda a finalização da corrida dentro do WarTracking
                      final int? xpGanhoNaGuerra = await Navigator.push<int>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WarTrackingScreen(),
                        ),
                      );
                      
                      // 2. Se pegou os dados de XP, repassa imediatamente para a HomeScreen salvar
                      if (context.mounted && xpGanhoNaGuerra != null) {
                        Navigator.pop(context, xpGanhoNaGuerra);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kNeonBlue,
                    ),
                    child: const Text(
                      "INICIAR GUERRA",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}