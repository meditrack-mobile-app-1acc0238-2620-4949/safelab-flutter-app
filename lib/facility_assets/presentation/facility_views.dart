import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const facilitiesView = CollectionView(
  collection: RecordCollection.facilities,
  titleEn: 'Facilities',
  titleEs: 'Sedes',
  subtitle: codeOrFacility,
);

const assetsView = CollectionView(
  collection: RecordCollection.assets,
  titleEn: 'Assets',
  titleEs: 'Activos',
  subtitle: _assetSubtitle,
);

/// The same assets, as the equipment tab names them.
const equipmentView = CollectionView(
  collection: RecordCollection.assets,
  titleEn: 'Equipment',
  titleEs: 'Equipos',
  subtitle: _assetSubtitle,
);

String _assetSubtitle(DataRecord asset) =>
    joinFields(asset, 'category', 'location');
