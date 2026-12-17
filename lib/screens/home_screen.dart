import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unimi_app/controllers/student_controller.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/screens/widgets/student_data_builder.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Future<void> _onRefresh() async {
    try {
      await ref.read(studentControllerProvider.notifier).refresh();
    } catch (_) {
      // The error is shown by StudentDataBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return StudentDataBuilder(builder: _buildContent);
  }

  Widget _buildContent(BuildContext context, StudentData data) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      triggerMode: RefreshIndicatorTriggerMode.anywhere,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black),
              children: [
                const TextSpan(
                  text: 'Bentornato,\n',
                  style: TextStyle(fontSize: 20),
                ),
                TextSpan(
                  text: data.profile.name,
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.bold),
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
