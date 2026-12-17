import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/controllers/auth_controller.dart';
import 'package:unimi_app/models/student_data.dart';
import 'package:unimi_app/screens/widgets/student_data_builder.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.onScrollUpdate});

  final Function(bool)? onScrollUpdate;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      bool atTop = _scrollController.position.pixels <= 0;
      if (widget.onScrollUpdate != null) widget.onScrollUpdate!(atTop);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StudentDataBuilder(builder: _buildContent);
  }

  Widget _buildContent(BuildContext context, StudentData data) {
    String? getNameAbbreviation() {
      if (data.profile.name.isEmpty) return null;
      final splittedName = data.profile.name.split(' ');
      if (splittedName.length < 2) return null;
      final String firstChar =
          splittedName[0].isNotEmpty ? splittedName[0][0] : '';
      final String secondChar =
          splittedName[1].isNotEmpty ? splittedName[1][0] : '';
      final String abbreviation = "$firstChar$secondChar";

      return abbreviation.length == 2 ? abbreviation : null;
    }

    Text? getNameAbbreviationWidget() {
      final String? abbreviation = getNameAbbreviation();

      return abbreviation != null ? Text(abbreviation) : null;
    }

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(0.0),
      children: [
        FTile(
          prefixIcon: FAvatar(
            image: const NetworkImage(''),
            fallback: getNameAbbreviationWidget(),
          ),
          title: Text(data.profile.name),
          subtitle: Text(data.profile.serialNumber),
          // suffixIcon: FIcon(FAssets.icons.chevronRight),
          // onPress: () {},
        ),
        const SizedBox(height: 20.0),
        FTileGroup(
          children: [
            FTile(
              prefixIcon: FIcon(FAssets.icons.user),
              title: const Text('Dati personali'),
              suffixIcon: FIcon(FAssets.icons.chevronRight),
              onPress: () => Navigator.of(context).pushNamed('/personal-data'),
            ),
            FTile(
              prefixIcon: FIcon(FAssets.icons.album),
              title: const Text('Piano di studi'),
              suffixIcon: FIcon(FAssets.icons.chevronRight),
              onPress: () => Navigator.of(context).pushNamed('/curriculum'),
            ),
          ],
        ),
        const SizedBox(height: 20.0),
        FTileGroup(
          children: [
            FTile(
              prefixIcon: FIcon(FAssets.icons.logOut),
              title: const Text('Esci'),
              onPress: () => ref.read(authControllerProvider.notifier).logout(),
            ),
          ],
        ),
        const SizedBox(height: 40.0),
        const SizedBox(height: 1000.0),
      ],
    );
  }
}
