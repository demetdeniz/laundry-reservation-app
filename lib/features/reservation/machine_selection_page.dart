import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'reservation_page.dart';

class MachineSelectionPage extends StatefulWidget {
  final String reservationType;

  const MachineSelectionPage({
    super.key,
    required this.reservationType,
  });

  @override
  State<MachineSelectionPage> createState() => _MachineSelectionPageState();
}

class _MachineSelectionPageState extends State<MachineSelectionPage> {
  late Future<List<dynamic>> machinesFuture;

  @override
  void initState() {
    super.initState();
    machinesFuture = ApiService.getMachines();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.reservationType == 'washing'
              ? 'Çamaşır Makinesi Seç'
              : 'Kurutma Makinesi Seç',
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<List<dynamic>>(
          future: machinesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Hata: ${snapshot.error}'),
              );
            }

            final allMachines = snapshot.data ?? [];
            final machines = allMachines
                .where((m) => m['type'] == widget.reservationType)
                .toList();

            if (machines.isEmpty) {
              return const Center(
                child: Text('Uygun makine bulunamadı'),
              );
            }

            return ListView.builder(
              itemCount: machines.length,
              itemBuilder: (context, index) {
                final machine = machines[index];
                final bool isBroken = machine['is_broken'] ?? false;
                final String name = machine['name'] ?? '';

                return Card(
                  color: isBroken ? Colors.red.shade100 : null,
                  child: ListTile(
                    leading: const Icon(Icons.local_laundry_service),
                    title: Text(name),
                    subtitle: Text(
                      isBroken ? 'Arızalı' : 'Seçilebilir',
                      style: TextStyle(
                        color: isBroken ? Colors.red : Colors.green,
                      ),
                    ),
                    trailing: isBroken
                        ? const Icon(Icons.block, color: Colors.red)
                        : const Icon(Icons.arrow_forward_ios),
                    onTap: isBroken
                        ? null
                        : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReservationPage(
                            title: widget.reservationType == 'washing'
                                ? 'Çamaşır'
                                : 'Kurutma',
                            machineName: name,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}