import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/repository/unimi_repository.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final data = ref.read(unimiRepositoryProvider.notifier).getData();

    String? getName() {
      return data['profile']?['name']?.toString();
    }

    Text getNameWidget() {
      return Text(getName() ?? 'Studente');
    }

    String? getNameAbbreviation() {
      final String? name = getName();
      final String firstChar = name?[0] ?? '';
      final String secondChar = name?.split(' ').last[0] ?? '';
      final String abbreviation = "$firstChar$secondChar";

      return abbreviation.length == 2 ? abbreviation : null;
    }

    Text? getNameAbbreviationWidget() {
      final String? abbreviation = getNameAbbreviation();

      return abbreviation != null ? Text(abbreviation) : null;
    }

    String? getSerialNumber() {
      return data?['profile']?['serialNumber']?.toString();
    }

    Text? getSerialNumberWidget() {
      final String? serialNumber = getSerialNumber();

      return serialNumber != null ? Text(serialNumber) : null;
    }

    return Column(
      children: [
        FTile(
          prefixIcon: FAvatar(
            image: const NetworkImage(''),
            fallback: getNameAbbreviationWidget(),
          ),
          title: getNameWidget(),
          subtitle: getSerialNumberWidget(),
          suffixIcon: FIcon(FAssets.icons.chevronRight),
          onPress: () {},
        ),
        const SizedBox(height: 20.0),
        FTileGroup(
          children: [
            FTile(
              prefixIcon: FIcon(FAssets.icons.user),
              title: const Text('Dati personali'),
              suffixIcon: FIcon(FAssets.icons.chevronRight),
              onPress: () {},
            ),
            FTile(
              prefixIcon: FIcon(FAssets.icons.album),
              title: const Text('Piano di studi'),
              suffixIcon: FIcon(FAssets.icons.chevronRight),
              onPress: () {},
            ),
          ],
        ),
      ],
    );
  }
}
