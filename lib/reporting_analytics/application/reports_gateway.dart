/// Port for report records.
abstract interface class ReportsGateway {
  /// Registers a report. The server keeps its data but builds no file.
  Future<void> create({required String title, required String facilityId});
}
