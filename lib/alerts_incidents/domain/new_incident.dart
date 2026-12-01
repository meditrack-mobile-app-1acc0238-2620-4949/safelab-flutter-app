/// An incident to open.
class NewIncident {
  const NewIncident({
    required this.title,
    required this.description,
    required this.facilityId,
  });

  final String title;
  final String description;
  final String facilityId;
}

/// The limits of the API for the description.
bool isValidIncidentDescription(String text) =>
    text.length >= 8 && text.length <= 500;
