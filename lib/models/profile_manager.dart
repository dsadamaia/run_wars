// lib/models/profile_manager.dart

class ProfileManager {
  
  // 1. Lista das novas Patentes Militares
  static const List<String> patentesMilitares = [
    "Recruta", "Soldado", "Cabo", "1º Sargento", "2º Sargento", 
    "3º Sargento", "Subtenente", "1º Tenente", "2º Tenente", 
    "Capitão", "Major", "Tenente-Coronel", "Coronel", 
    "Almirante", "General", "Brigadeiro"
  ];

  // 2. Estrutura de Skins para Monetização
  // Cada skin tem um identificador, nome, cor (hex) e preço.
  // Preço 0.0 indica que é gratuita (já desbloqueada).
  static const List<Map<String, dynamic>> skinsDisponiveis = [
    {"id": "neon_blue", "nome": "Neon Blue", "cor": 0xFF00E5FF, "preco": 0.0},
    {"id": "cyber_pink", "nome": "Cyber Pink", "cor": 0xFFFF00FF, "preco": 1.99},
    {"id": "acid_green", "nome": "Acid Green", "cor": 0xFF76FF03, "preco": 2.99},
    {"id": "toxicity_orange", "nome": "Toxicity Orange", "cor": 0xFFFF9100, "preco": 2.99},
  ];

  // 3. Lógica: Obter patente baseada no nível atual
  static String obterPatente(int nivel) {
    // Se o nível estiver fora do limite, retorna a última patente (Brigadeiro)
    if (nivel <= 0) return patentesMilitares.first;
    if (nivel > patentesMilitares.length) return patentesMilitares.last;
    
    return patentesMilitares[nivel - 1];
  }

  // 4. Lógica: Obter cor da skin pelo ID
  static int obterCorSkin(String skinId) {
    var skin = skinsDisponiveis.firstWhere(
      (s) => s['id'] == skinId, 
      orElse: () => skinsDisponiveis.first
    );
    return skin['cor'];
  }
}