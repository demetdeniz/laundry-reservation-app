import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../services/api_service.dart';
import '../auth/login_page.dart';
import '../reservation/machine_selection_page.dart';
import '../reservation/my_reservations_page.dart';

class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  late Future<List<dynamic>> machinesFuture;

  @override
  void initState() {
    super.initState();
    machinesFuture = ApiService.getMachines();
  }

  void refreshMachines() {
    setState(() {
      machinesFuture = ApiService.getMachines();
    });
  }

  void logout() {
    AppData.currentUserEmail = '';
    AppData.currentUserRole = '';

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Öğrenci Paneli'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(
              Icons.local_laundry_service,
              size: 90,
              color: Colors.indigo,
            ),
            const SizedBox(height: 20),
            const Text(
              'Hoş geldiniz, öğrenci',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mevcut Makineler',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: refreshMachines,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: machinesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Hata: ${snapshot.error}'),
                    );
                  }

                  final machines = snapshot.data ?? [];

                  if (machines.isEmpty) {
                    return const Center(
                      child: Text('Makine bulunamadı'),
                    );
                  }

                  return ListView.builder(
                    itemCount: machines.length,
                    itemBuilder: (context, index) {
                      final machine = machines[index];
                      final bool isBroken = machine['is_broken'] ?? false;
                      final String type = machine['type'] ?? '';
                      final String name = machine['name'] ?? '';

                      return Card(
                        color: isBroken ? Colors.red.shade100 : null,
                        child: ListTile(
                          leading: Icon(
                            type == 'washing'
                                ? Icons.local_laundry_service
                                : Icons.dry,
                            color:
                            type == 'washing' ? Colors.blue : Colors.orange,
                          ),
                          title: Text(name),
                          subtitle: Text(
                            '$type • ${isBroken ? "Arızalı" : "Kullanılabilir"}',
                            style: TextStyle(
                              color: isBroken ? Colors.red : Colors.green,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MachineSelectionPage(
                        reservationType: 'washing',
                      ),
                    ),
                  );
                },
                child: const Text('Çamaşır Makinesi Rezervasyonu'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MachineSelectionPage(
                        reservationType: 'drying',
                      ),
                    ),
                  );
                },
                child: const Text('Kurutma Makinesi Rezervasyonu'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MyReservationsPage(),
                    ),
                  );
                },
                child: const Text('Rezervasyonlarım'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton(
                onPressed: logout,
                child: const Text('Çıkış Yap'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}