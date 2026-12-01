import 'package:flutter/material.dart';

import '../shared/widgets/safelab_widgets.dart';
import 'app_state.dart';
import 'sign_out_card.dart';

/// What a platform administrator sees until the console is built.
class PlatformPendingScreen extends StatelessWidget {
  const PlatformPendingScreen({
    super.key,
    required this.state,
    required this.onSignOut,
  });
  final SafeLabState state;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => ScreenBody(
    children: [
      HeroPanel(
        title: state.t('Platform console', 'Consola de plataforma'),
        subtitle: 'SafeLab Platform',
      ),
      const SizedBox(height: 17),
      EmptyState(
        message: state.t(
          'The platform console is not available in this version yet. You can view your profile or sign out.',
          'La consola de plataforma aún no está disponible en esta versión. Puedes ver tu perfil o cerrar sesión.',
        ),
      ),
      const SizedBox(height: 11),
      SignOutCard(state: state, onSignOut: onSignOut),
    ],
  );
}
