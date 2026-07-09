import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'screen/run_mode_screen.dart';
import 'screen/war_mode_screen.dart';


class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int currentIndex = 0;

  final pages = const [
    HomeDashboard(),
    MapPage(),
    RankingPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF151B2E),
        selectedIndex: currentIndex,
        onDestinationSelected: (value) {
          setState(() {
            currentIndex = value;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: "Home"),
          NavigationDestination(icon: Icon(Icons.map), label: "Mapa"),
          NavigationDestination(icon: Icon(Icons.emoji_events), label: "Ranking"),
          NavigationDestination(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  Position? currentPosition;
  String status = "Pronto para conquistar territórios";

  Future<void> getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      setState(() => status = "GPS desativado");
      return;
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => status = "Permissão negada");
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      currentPosition = position;
      status = "Território detectado!";
    });
  }

  Widget statCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        height: 120,
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFF151B2E),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.cyanAccent, size: 32),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title),
          ],
        ),
      ),
    );
  }

  void openModes() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151B2E),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("ESCOLHA SEU MODO", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const RunModeScreen()));
                },
                child: const Text("RUN MODE"),
              ),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const WarModeScreen()));
                },
                child: const Text("WAR MODE"),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("RUNWARS",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
                ),
                CircleAvatar(
                  backgroundColor: Colors.cyanAccent,
                  child: const Icon(Icons.person, color: Colors.black),
                )
              ],
            ),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF151B2E),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                children: [
                  const Text("Nível 12", style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(value: 0.75, borderRadius: BorderRadius.circular(20)),
                  const SizedBox(height: 10),
                  const Text("2430 / 3000 XP"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                statCard("Territórios", "14", Icons.flag),
                statCard("KM Hoje", "8.7", Icons.directions_run),
              ],
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF151B2E),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(status, style: const TextStyle(fontSize: 18)),
                  if (currentPosition != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(
                        children: [
                          Text("Lat: ${currentPosition!.latitude}"),
                          Text("Lng: ${currentPosition!.longitude}"),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 70,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: openModes,
                icon: const Icon(Icons.flash_on),
                label: const Text("INICIAR MISSÃO", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text("Mapa de Territórios\n(Em breve)", textAlign: TextAlign.center, style: TextStyle(fontSize: 24)),
      ),
    );
  }
}

class RankingPage extends StatelessWidget {
  const RankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ranking")),
      body: ListView(
        children: const [
          ListTile(leading: Icon(Icons.emoji_events), title: Text("Pedro"), trailing: Text("154")),
          ListTile(leading: Icon(Icons.emoji_events), title: Text("Lucas"), trailing: Text("131")),
          ListTile(leading: Icon(Icons.emoji_events), title: Text("Ana"), trailing: Text("120")),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text("Perfil do Jogador", style: TextStyle(fontSize: 24))),
    );
  }
}
