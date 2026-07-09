import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color kBackgroundColor = Color(0xFF070B13);
const Color kSecondaryBackgroundColor = Color(0xFF111A38);
const Color kNeonBlue = Color(0xFF00D4FF);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFB0BEC5);

// Lista de cores disponíveis (no futuro, algumas podem ser bloqueadas/skins premium)
final List<Map<String, dynamic>> kCoresDisponiveis = [
  {'nome': 'Neon Blue', 'color': const Color(0xFF00D4FF)},
  {'nome': 'Cyber Pink', 'color': const Color(0xFFFF007F)},
  {'nome': 'Acid Green', 'color': const Color(0xFF39FF14)},
  {'nome': 'Toxicity Orange', 'color': const Color(0xFFFF5E00)},
];

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  int _corSelecionadaIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarConfiguracoes();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // 📥 Carrega o Nickname e a Cor salva do Operador
  Future<void> _carregarConfiguracoes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _nameController.text = prefs.getString('nickname_operador') ?? 'OPERADOR_DANIEL';
        _corSelecionadaIndex = prefs.getInt('cor_territorio_index') ?? 0;
      });
    } catch (e) {
      debugPrint("Erro ao carregar configurações: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 💾 Salva os dados localmente e sincroniza o Nickname no Firebase
  Future<void> _salvarConfiguracoes() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("O nome do operador não pode estar vazio!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      String novoNick = _nameController.text.trim().toUpperCase();

      await prefs.setString('nickname_operador', novoNick);
      await prefs.setInt('cor_territorio_index', _corSelecionadaIndex);

      // Sincroniza o novo Nickname com o banco de dados para refletir no Ranking
      await FirebaseFirestore.instance
          .collection('users')
          .doc('jogador_local')
          .set({
            'nickname': novoNick,
          }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: kNeonBlue,
            content: Text(
              "DADOS ATUALIZADOS NA REDE NEURAL!",
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint("Erro ao salvar configurações: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Color corTemaAtual = kCoresDisponiveis[_corSelecionadaIndex]['color'];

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
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // HEADER
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back, color: corTemaAtual),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            "SETTINGS",
                            style: TextStyle(
                              color: kWhite,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),

                      // SEÇÃO 1: IDENTIDADE DO OPERADOR
                      const Text(
                        "IDENTIDADE DO OPERADOR (RANKING)",
                        style: TextStyle(
                          color: kLightGray,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _nameController,
                        style: const TextStyle(color: kWhite),
                        maxLength: 18,
                        decoration: InputDecoration(
                          counterStyle: const TextStyle(color: kLightGray),
                          filled: true,
                          fillColor: kSecondaryBackgroundColor.withOpacity(0.5),
                          prefixIcon: Icon(Icons.badge, color: corTemaAtual),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Colors.white10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(color: corTemaAtual, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // SEÇÃO 2: ESTÉTICA DO TERRITÓRIO (FUTURAS SKINS)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "COR DA MARCAÇÃO DE TERRITÓRIO",
                            style: TextStyle(
                              color: kLightGray,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                        ),
                      ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.amber.withOpacity(0.4)),
                            ),
                            child: const Text(
                              "SKINS",
                              style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 15),
                      
                      // Grid de Seleção de Cores/Skins
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 2.5,
                        ),
                        itemCount: kCoresDisponiveis.length,
                        itemBuilder: (context, index) {
                          bool selecionado = _corSelecionadaIndex == index;
                          Color corCard = kCoresDisponiveis[index]['color'];

                          return InkWell(
                            onTap: () => setState(() => _corSelecionadaIndex = index),
                            borderRadius: BorderRadius.circular(15),
                            child: Container(
                              decoration: BoxDecoration(
                                color: kSecondaryBackgroundColor.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: selecionado ? corCard : Colors.white10,
                                  width: selecionado ? 2 : 1,
                                ),
                                boxShadow: selecionado ? [
                                  BoxShadow(color: corCard.withOpacity(0.2), blurRadius: 10)
                                ] : [],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(shape: BoxShape.circle, color: corCard),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    kCoresDisponiveis[index]['nome'],
                                    style: TextStyle(
                                      color: selecionado ? kWhite : kLightGray,
                                      fontWeight: selecionado ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 50),

                      // BOTÃO SALVAR COM GLOW ADAPTATIVO
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: corTemaAtual.withOpacity(0.4),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _salvarConfiguracoes,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: corTemaAtual,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            child: const Text(
                              "GRAVAR ALTERAÇÕES",
                              style: TextStyle(
                                color: kBackgroundColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                letterSpacing: 1.5,
                              ),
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