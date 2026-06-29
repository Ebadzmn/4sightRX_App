class AdmissionDecisionRequestModel {
  List<AdmissionDecisionMedicationRequest> medications;

  AdmissionDecisionRequestModel({required this.medications});

  Map<String, dynamic> toJson() {
    return {
      "medications": medications.map((e) => e.toJson()).toList(),
    };
  }
}

class AdmissionDecisionMedicationRequest {
  String medicationName;
  String strength;
  String route;

  AdmissionDecisionMedicationRequest({
    required this.medicationName,
    required this.strength,
    required this.route,
  });

  Map<String, dynamic> toJson() {
    return {
      "medicationName": medicationName,
      "strength": strength,
      "route": route,
    };
  }
}
