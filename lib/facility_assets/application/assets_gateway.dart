import '../domain/asset_input.dart';

/// Port for the changes of equipment.
abstract interface class AssetsGateway {
  Future<void> create(NewAsset asset);

  Future<void> update(String assetId, AssetChanges changes);

  /// The server refuses while other records are linked to it.
  Future<void> delete(String assetId);
}
