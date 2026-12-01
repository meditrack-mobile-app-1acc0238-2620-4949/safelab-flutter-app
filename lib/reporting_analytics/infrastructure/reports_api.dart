import '../../shared/application/api_client.dart';
import '../application/reports_gateway.dart';

/// [ReportsGateway] over the SafeLab API, with the data the Android app sends.
class ReportsApi implements ReportsGateway {
  const ReportsApi(this._client);

  final ApiClient _client;

  @override
  Future<void> create({required String title, required String facilityId}) =>
      _client.send(
        ApiMethod.post,
        '/reportinganalytics/reports',
        body: {
          'title': title,
          'type': 'Operational',
          'format': 'CSV',
          'status': 'ready',
          'facilityId': facilityId,
        },
      );
}
