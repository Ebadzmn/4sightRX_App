class AdmissionDecisionResponseModel {
  final List<AdmissionDecisionMedicationResponse> medications;
  final AdmissionDecisionSummary summary;

  AdmissionDecisionResponseModel({
    required this.medications,
    required this.summary,
  });

  factory AdmissionDecisionResponseModel.fromJson(Map<String, dynamic> json) {
    var medicationsList = (json['extractedMedications'] ?? json['medications']) as List? ?? [];
    
    var parsedMedications = medicationsList
        .map((e) => AdmissionDecisionMedicationResponse.fromJson(e))
        .toList();

    AdmissionDecisionSummary parsedSummary;
    if (json['summary'] != null) {
      parsedSummary = AdmissionDecisionSummary.fromJson(json['summary']);
    } else {
      double totalCurrent = 0;
      double totalAlternative = 0;
      double totalMonthlySavings = 0;
      double totalYearlySavings = 0;
      
      for (var med in parsedMedications) {
        totalCurrent += double.tryParse(med.currentCost ?? '0') ?? 0;
        totalAlternative += double.tryParse(med.alternativeCost ?? '0') ?? 0;
        totalMonthlySavings += double.tryParse(med.monthlySavings ?? '0') ?? 0;
        totalYearlySavings += double.tryParse(med.yearlySavings ?? '0') ?? 0;
      }
      
      parsedSummary = AdmissionDecisionSummary(
        totalCurrentMonthlyCost: totalCurrent.toStringAsFixed(2),
        totalAlternativeMonthlyCost: totalAlternative.toStringAsFixed(2),
        totalMonthlySavings: totalMonthlySavings.toStringAsFixed(2),
        totalYearlySavings: totalYearlySavings.toStringAsFixed(2),
      );
    }

    return AdmissionDecisionResponseModel(
      medications: parsedMedications,
      summary: parsedSummary,
    );
  }
}

class AdmissionDecisionMedicationResponse {
  final String medicationName;
  final String? currentCost;
  final String? alternativeMedication;
  final String? alternativeCost;
  final String? monthlySavings;
  final String? yearlySavings;
  final String? hospiceCovered;
  final String? matchType;
  final String? recommendation;

  AdmissionDecisionMedicationResponse({
    required this.medicationName,
    this.currentCost,
    this.alternativeMedication,
    this.alternativeCost,
    this.monthlySavings,
    this.yearlySavings,
    this.hospiceCovered,
    this.matchType,
    this.recommendation,
  });

  factory AdmissionDecisionMedicationResponse.fromJson(Map<String, dynamic> json) {
    return AdmissionDecisionMedicationResponse(
      medicationName: json['medicationName'] ?? '',
      currentCost: (json['currentMonthlyCost'] ?? json['currentCost'])?.toString(),
      alternativeMedication: json['alternativeMedication']?.toString(),
      alternativeCost: (json['alternativeMonthlyCost'] ?? json['alternativeCost'])?.toString(),
      monthlySavings: (json['estimatedMonthlySavings'] ?? json['monthlySavings'])?.toString(),
      yearlySavings: (json['estimatedYearlySavings'] ?? json['yearlySavings'])?.toString(),
      hospiceCovered: json['hospiceCovered']?.toString(),
      matchType: json['matchType']?.toString(),
      recommendation: json['recommendation']?.toString(),
    );
  }
}

class AdmissionDecisionSummary {
  final String totalCurrentMonthlyCost;
  final String totalAlternativeMonthlyCost;
  final String totalMonthlySavings;
  final String totalYearlySavings;

  AdmissionDecisionSummary({
    required this.totalCurrentMonthlyCost,
    required this.totalAlternativeMonthlyCost,
    required this.totalMonthlySavings,
    required this.totalYearlySavings,
  });

  factory AdmissionDecisionSummary.fromJson(Map<String, dynamic> json) {
    return AdmissionDecisionSummary(
      totalCurrentMonthlyCost: json['totalCurrentMonthlyCost']?.toString() ?? '0',
      totalAlternativeMonthlyCost: json['totalAlternativeMonthlyCost']?.toString() ?? '0',
      totalMonthlySavings: json['totalMonthlySavings']?.toString() ?? '0',
      totalYearlySavings: json['totalYearlySavings']?.toString() ?? '0',
    );
  }

  factory AdmissionDecisionSummary.empty() {
    return AdmissionDecisionSummary(
      totalCurrentMonthlyCost: '0',
      totalAlternativeMonthlyCost: '0',
      totalMonthlySavings: '0',
      totalYearlySavings: '0',
    );
  }
}
