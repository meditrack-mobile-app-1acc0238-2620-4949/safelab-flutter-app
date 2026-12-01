import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../domain/data_record.dart';
import '../widgets/safelab_widgets.dart';
import 'collection_view.dart';
import 'error_messages.dart';

/// Fields that are never shown.
const _hiddenFields = {'password', 'token', 'resourceIds', 'facilityIds'};

/// The fields of a record, as the Android app lists them: the first 18, without
/// lists or nested objects.
List<MapEntry<String, Object>> detailFields(DataRecord record) => [
  for (final MapEntry(:key, :value)
      in record.fields.entries
          .where((entry) => !_hiddenFields.contains(entry.key))
          .take(18))
    if (value != null && value is! Map && value is! List) MapEntry(key, value),
];

/// Name of a field. Fields without a translation keep the server's name.
String fieldLabel(String key, Translate t) => switch (key) {
  'id' => 'ID',
  'name' => t('Name', 'Nombre'),
  'fullName' => t('Full name', 'Nombre completo'),
  'email' => t('Email', 'Correo electrónico'),
  'role' => t('Role', 'Rol'),
  'status' => t('Status', 'Estado'),
  'organization' => t('Organization', 'Empresa'),
  'organizationId' => t('Organization ID', 'ID de empresa'),
  'facilityId' => t('Facility ID', 'ID de sede'),
  'assetId' => t('Equipment ID', 'ID de equipo'),
  'sensorId' => t('Sensor ID', 'ID de sensor'),
  'severity' => t('Severity', 'Gravedad'),
  'date' => t('Date', 'Fecha'),
  'dueDate' => t('Due date', 'Vencimiento'),
  'createdAt' => t('Created at', 'Fecha de registro'),
  'amount' => t('Amount', 'Importe'),
  'code' => t('Code', 'Código'),
  'action' => t('Action', 'Acción'),
  'actor' => t('Actor', 'Responsable'),
  _ => key.replaceAllMapped(
    RegExp('([a-z])([A-Z])'),
    (match) => '${match[1]} ${match[2]}',
  ),
};

class RecordDetailDialog extends StatelessWidget {
  const RecordDetailDialog({
    super.key,
    required this.state,
    required this.view,
    required this.record,
  });
  final SafeLabState state;
  final CollectionView view;
  final DataRecord record;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      view.title(record),
      style: const TextStyle(fontWeight: FontWeight.w800),
    ),
    content: SizedBox(
      width: double.maxFinite,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 400),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final MapEntry(:key, :value) in detailFields(record))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fieldLabel(key, state.t),
                          style: TextStyle(
                            fontSize: 12,
                            color: mutedColor(context),
                          ),
                        ),
                        if (key == 'status')
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: StatusPill(
                              '$value',
                              collection: view.collection,
                              t: state.t,
                            ),
                          )
                        else
                          Text('$value'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(state.t('Close', 'Cerrar')),
      ),
    ],
  );
}
