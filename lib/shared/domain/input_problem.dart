/// Why what the user typed cannot be sent.
enum InputProblem {
  missingNameOrFacility,
  equipmentRequired,
  assetNameLength,
  assetFields,
  inspectionDate,
  responsibleNotAllowed,
  incidentDescriptionLength,
  sensorRange,
  readingNotNumeric,
  platformReadingOutOfRange,

  // Registration and invitations.
  names,
  phone,
  email,
  password,
  invitationCode,
  companyDetails,
  termsNotAccepted,

  // Profile.
  profileFirstNames,
  profileLastNames,
  profilePhone,
  age,
  city,
  jobTitle,
  emailChange,
}
