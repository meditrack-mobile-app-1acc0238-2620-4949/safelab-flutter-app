import 'package:flutter/material.dart';

import '../shared/widgets/safelab_widgets.dart';
import 'app_state.dart';

class SignOutCard extends StatelessWidget {
  const SignOutCard({super.key, required this.state, required this.onSignOut});
  final SafeLabState state;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return SafeLabPanel(
      onTap: onSignOut,
      child: Row(
        children: [
          Icon(Icons.logout, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              state.t('Sign out', 'Cerrar sesión'),
              style: TextStyle(color: color, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
