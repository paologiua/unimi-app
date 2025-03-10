import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/repository/unimi_repository.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late StudentData data;

  @override
  void initState() {
    super.initState();

    data = ref.read(unimiRepositoryProvider.notifier).getData();
    log(data.toString());
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 2));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      triggerMode: RefreshIndicatorTriggerMode.anywhere,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Benvenuto, ${data.profile.name}!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          FCard(
            title: const Text('Profilo'),
            subtitle: const SizedBox(height: 10),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      'Matricola',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        data.profile.serialNumber,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Tipo di corso',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        data.profile.degreeType,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Corso',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        data.profile.degree,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Anno',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        data.profile.year.toString(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Sezione Menù
          const Text(
            'Seleziona una sezione:',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MenuCard(icon: Icons.book, title: 'Corsi'),
              MenuCard(icon: Icons.calendar_today, title: 'Eventi'),
              MenuCard(icon: Icons.assignment_turned_in, title: 'Esami'),
            ],
          ),
          const SizedBox(height: 20),

          // Sezione Notizie
          const Text(
            'Notizie recenti:',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 2,
            child: ListTile(
              title:
                  const Text('Il prossimo esame di matematica è il 15 Marzo'),
              subtitle: const Text('Scopri di più...'),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () {
                // Aggiungi la navigazione
              },
            ),
          ),
          const SizedBox(height: 20),

          // Sezione Eventi
          const Text(
            'Prossimi eventi:',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 2,
            child: ListTile(
              title:
                  const Text('Conferenza sulla ricerca scientifica - 12 Marzo'),
              subtitle: const Text('Registrati ora!'),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () {
                // Aggiungi la navigazione
              },
            ),
          ),
        ],
      ),
    );
  }
}

class MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const MenuCard({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: const Color(0xFF003366),
          child: Icon(
            icon,
            color: Colors.white,
            size: 30,
          ),
        ),
        const SizedBox(height: 10),
        Text(title),
      ],
    );
  }
}
