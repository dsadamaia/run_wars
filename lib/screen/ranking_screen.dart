import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color kBackgroundColor = Color(0xFF070B13);
const Color kSecondaryBackgroundColor = Color(0xFF111A38);
const Color kNeonBlue = Color(0xFF00D4FF);
const Color kNeonGold = Color(0xFFFFD700);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFB0BEC5);

class RankingScreen extends StatelessWidget {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              // HEADER DA TELA
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: kNeonBlue),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "LEADERBOARD",
                      style: TextStyle(
                        color: kWhite,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),

              // STREAM EM TEMPO REAL DO FIREBASE
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .orderBy('xp', descending: true) // Ordena do maior XP para o menor
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          "Erro ao sintonizar rede neural...",
                          style: TextStyle(color: Colors.redAccent, fontSize: 16),
                        ),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: kNeonBlue),
                      );
                    }

                    final docs = snapshot.data?.docs ?? [];

                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          "Nenhum operador detectado na rede.",
                          style: TextStyle(color: kLightGray, fontSize: 16),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final dados = docs[index].data() as Map<String, dynamic>;
                        final String nickname = docs[index].id == 'jogador_local' 
                            ? "OPERADOR_DANIEL (Você)" 
                            : (dados['nickname'] ?? "UNKNOWN_RUNNER");
                        final int xp = dados['xp'] ?? 0;
                        final int posicao = index + 1;

                        // Estilização especial para o Top 3 (Pódio)
                        bool isTop3 = posicao <= 3;
                        Color corPosicao = isTop3 ? kNeonGold : kNeonBlue;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: docs[index].id == 'jogador_local'
                                ? kNeonBlue.withOpacity(0.15) // Destaque para o card do Daniel
                                : kSecondaryBackgroundColor.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: docs[index].id == 'jogador_local'
                                  ? kNeonBlue
                                  : (isTop3 ? kNeonGold.withOpacity(0.5) : Colors.white10),
                              width: docs[index].id == 'jogador_local' ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Posição no Ranking com medalha ou número
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: corPosicao.withOpacity(0.2),
                                ),
                                child: Center(
                                  child: Text(
                                    isTop3 ? "🥇🥈🥉"[posicao - 1] : "$posicao",
                                    style: TextStyle(
                                      color: corPosicao,
                                      fontWeight: FontWeight.bold,
                                      fontSize: isTop3 ? 20 : 16,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),

                              // Nome do Operador
                              Expanded(
                                child: Text(
                                  nickname,
                                  style: TextStyle(
                                    color: kWhite,
                                    fontWeight: docs[index].id == 'jogador_local'
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    fontSize: 16,
                                  ),
                                ),
                              ),

                              // XP do rival
                              Row(
                                children: [
                                  const Icon(Icons.bolt, color: kNeonBlue, size: 18),
                                  const SizedBox(width: 3),
                                  Text(
                                    "$xp XP",
                                    style: const TextStyle(
                                      color: kWhite,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}