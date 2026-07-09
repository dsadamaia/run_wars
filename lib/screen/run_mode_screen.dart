import 'package:flutter/material.dart';
import 'package:run_wars/screen/run_tracking_screen.dart';

const Color kBackgroundColor = Color(0xFF070B13);
const Color kSecondaryBackgroundColor = Color(0xFF111A38);
const Color kNeonBlue = Color(0xFF00D4FF);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFB0BEC5);

class RunModeScreen extends StatelessWidget {
  const RunModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kSecondaryBackgroundColor,
        title: const Text(
          "RUN MODE",
          style: TextStyle(
            color: kWhite,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kNeonBlue),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // STATUS DO GPS
              const Text(
                "🟢 GPS PRONTO",
                style: TextStyle(
                  color: kNeonBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // CARD DE MISSÃO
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
                    Text(
                      "MISSÃO ATIVA",
                      style: TextStyle(
                        color: kWhite,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text("✓ Rua da Lama",
                        style: TextStyle(color: kWhite, fontSize: 18)),
                    SizedBox(height: 5),
                    Text("□ Av. Rio Branco",
                        style: TextStyle(color: kWhite, fontSize: 18)),
                    SizedBox(height: 15),
                    Text(
                      "Progresso: 65%",
                      style: TextStyle(color: kLightGray),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // XP TOTAL
              const Text(
                "XP TOTAL",
                style: TextStyle(
                  color: kWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                "12450 XP",
                style: TextStyle(
                  color: kNeonBlue,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              // BOTÃO INICIAR CORRIDA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RunTrackingScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kNeonBlue,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  child: const Text(
                    "INICIAR CORRIDA",
                    style: TextStyle(
                      color: kBackgroundColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
