import '../../shared/application/api_client.dart';
import '../application/assets_gateway.dart';
import '../domain/asset_input.dart';

/// [AssetsGateway] over the SafeLab API, with the data the Android app sends.
class AssetsApi implements AssetsGateway {
  const AssetsApi(this._client);

  static const _path = '/facilityassets/assets';

  final ApiClient _client;

  @override
  Future<void> create(NewAsset asset) => _client.send(
    ApiMethod.post,
    _path,
    body: {
      'name': asset.name,
      'category': 'Cold Storage',
      'facilityId': asset.facilityId,
      'storageUnit': 'Local',
      'location': asset.location,
      'status': 'compliant',
      'responsible': asset.responsible,
      'responsibleUserId': ?asset.responsibleUserId,
    },
  );

  @override
  Future<void> update(String assetId, AssetChanges changes) {
    final assignment = changes.assignment;
    return _client.send(
      ApiMethod.patch,
      _pathOf(assetId),
      body: {
        'name': changes.name,
        'category': changes.category,
        'storageUnit': changes.storageUnit,
        'location': changes.location,
        'facilityId': changes.facilityId,
        'status': changes.status,
        if (changes.lastInspection.isNotEmpty)
          'lastInspection': changes.lastInspection,
        // An explicit null removes the responsible employee.
        if (assignment != null) 'responsibleUserId': assignment.userId,
      },
    );
  }

  @override
  Future<void> delete(String assetId) =>
      _client.send(ApiMethod.delete, _pathOf(assetId));

  static String _pathOf(String assetId) =>
      '$_path/${Uri.encodeComponent(assetId)}';
}
