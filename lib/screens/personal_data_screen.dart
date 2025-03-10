import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/models/profile_data.dart';
import 'package:unimi_app/repository/unimi_repository.dart';

class PersonalDataScreen extends ConsumerStatefulWidget {
  const PersonalDataScreen({super.key});

  @override
  ConsumerState<PersonalDataScreen> createState() => _PersonalDataScreenState();
}

class _PersonalDataScreenState extends ConsumerState<PersonalDataScreen> {
  @override
  Widget build(BuildContext context) {
    final ProfileData data =
        ref.read(unimiRepositoryProvider.notifier).getProfileData();

    return FScaffold(
      header: FHeader(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.pop(context),
              child: const Icon(CupertinoIcons.back, size: 24),
            ),
            const Text('Dati personali', style: TextStyle(fontSize: 20.0)),
            const SizedBox(width: 44.0),
          ],
        ),
      ),
      content: ListView(
        padding: const EdgeInsets.all(5.0),
        children: [
          FTileGroup(
            label: const Text('Studente'),
            children: [
              FTile(
                title: const Text('Nome e cognome'),
                subtitle: Text(data.name),
              ),
              FTile(
                title: const Text('Matricola'),
                subtitle: Text(data.serialNumber),
              ),
              FTile(
                title: const Text('Residenza'),
                subtitle: Text(data.residence),
              ),
              FTile(
                title: const Text('Domicilio'),
                subtitle: Text(data.domicile),
              ),
            ],
          ),
          const SizedBox(height: 20.0),
          FTileGroup(
            label: const Text('Iscrizione'),
            children: [
              FTile(
                title: const Text('Tipo di corso'),
                subtitle: Text(data.degreeType),
              ),
              FTile(
                title: const Text('Corso'),
                subtitle: Text(data.degree),
              ),
              FTile(
                title: const Text('Anno'),
                subtitle: Text(data.year.toString()),
              ),
              FTile(
                title: const Text('Tipo di iscrizione'),
                subtitle: Text(data.entryType),
              ),
              FTile(
                title: const Text('Ultimo anno di iscrizione'),
                subtitle: Text(data.lastEnrolmentYear),
              ),
            ],
          ),
          const SizedBox(height: 20.0),
          FTileGroup(
            label: const Text('Contatti'),
            children: [
              FTile(
                title: const Text('Email'),
                subtitle: Text(data.email),
              ),
              FTile(
                title: const Text('Numero di telefono (residenza)'),
                subtitle: Text(data.residencePhoneNumber),
              ),
              FTile(
                title: const Text('Numero di telefono (domicilio)'),
                subtitle: Text(data.domicilePhoneNumber),
              ),
            ],
          ),
          const SizedBox(height: 40.0),
        ],
      ),
    );
  }
}
