import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const complianceRulesView = CollectionView(
  collection: RecordCollection.complianceRules,
  titleEn: 'Environmental rules',
  titleEs: 'Reglas ambientales',
  subtitle: codeOrFacility,
);

const complianceEvaluationsView = CollectionView(
  collection: RecordCollection.complianceEvaluations,
  titleEn: 'Evaluations',
  titleEs: 'Evaluaciones',
  title: idTitle,
  subtitle: _evaluationSubtitle,
);

const complianceViolationsView = CollectionView(
  collection: RecordCollection.complianceViolations,
  titleEn: 'Violations',
  titleEs: 'Incumplimientos',
  title: idTitle,
  subtitle: codeOrFacility,
);

String _evaluationSubtitle(DataRecord evaluation) =>
    joinFields(evaluation, 'ruleId', 'value');
