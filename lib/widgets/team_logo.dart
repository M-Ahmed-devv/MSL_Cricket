import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/colors.dart';
import '../models/team.dart';

class TeamLogo extends StatelessWidget {
  const TeamLogo({super.key, required this.team, this.size = 44});

  final Team team;
  final double size;

  @override
  Widget build(BuildContext context) {
    final logo = team.logo;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.lightBlue,
      backgroundImage: logo == null ? null : MemoryImage(base64Decode(logo)),
      child: logo == null
          ? Text(team.name.isEmpty ? '?' : team.name[0].toUpperCase())
          : null,
    );
  }
}
