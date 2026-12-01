import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/widgets/safelab_widgets.dart';
import 'remote_views.dart';

/// The devices that accept commands. Choosing one asks for confirmation.
class RemoteCommandPanel extends StatelessWidget {
  const RemoteCommandPanel({
    super.key,
    required this.state,
    required this.actuators,
    required this.onChoose,
  });
  final SafeLabState state;
  final List<DataRecord> actuators;

  /// `null` while another change is being sent.
  final ValueChanged<DataRecord>? onChoose;

  @override
  Widget build(BuildContext context) {
    if (actuators.isEmpty) return const SizedBox.shrink();
    final choose = onChoose;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          state.t('Authorized remote commands', 'Comandos remotos autorizados'),
        ),
        for (final actuator in actuators)
          RecordCard(
            title: actuatorsView.title(actuator),
            subtitle: state.t(
              'Confirm before simulating a command',
              'Confirmar antes de simular un comando',
            ),
            onTap: choose == null ? null : () => choose(actuator),
          ),
      ],
    );
  }
}
