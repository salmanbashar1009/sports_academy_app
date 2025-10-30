class SessionFormModel {
  String? sessionType;
  DateTime? dateTime;
  String? location;
  String? intensity;
  String? notes;
  bool repeatSession;
  bool cancelled;

  SessionFormModel({
    this.sessionType,
    this.dateTime,
    this.location,
    this.intensity,
    this.notes,
    this.repeatSession = false,
    this.cancelled = false,
  });
}
