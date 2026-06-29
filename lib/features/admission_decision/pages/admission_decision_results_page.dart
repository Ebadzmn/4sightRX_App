import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admission_decision_controller.dart';
import '../../../data/models/admission_decision_response_model.dart';

class AdmissionDecisionResultsPage extends StatelessWidget {
  const AdmissionDecisionResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdmissionDecisionController>();
    final result = controller.analysisResult.value;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Results')),
        body: const Center(child: Text('No results available.')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Analysis Results',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cost Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 16),
            _buildSummaryGrid(result.summary),
            const SizedBox(height: 32),
            const Text(
              'Medication Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 16),
            _buildMedicationsList(result.medications),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(AdmissionDecisionSummary summary) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildSummaryCard(
          title: 'Current Monthly Cost',
          value: '\$${summary.totalCurrentMonthlyCost}',
          color: const Color(0xFFEFF6FF),
          textColor: const Color(0xFF1E40AF),
        ),
        _buildSummaryCard(
          title: 'Alternative Monthly Cost',
          value: '\$${summary.totalAlternativeMonthlyCost}',
          color: const Color(0xFFF0FDF4),
          textColor: const Color(0xFF166534),
        ),
        _buildSummaryCard(
          title: 'Monthly Savings',
          value: '\$${summary.totalMonthlySavings}',
          color: const Color(0xFFFEF2F2),
          textColor: const Color(0xFF991B1B),
        ),
        _buildSummaryCard(
          title: 'Yearly Savings',
          value: '\$${summary.totalYearlySavings}',
          color: const Color(0xFFFFFBEB),
          textColor: const Color(0xFF92400E),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              color: textColor.withOpacity(0.8),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationsList(List<AdmissionDecisionMedicationResponse> medications) {
    if (medications.isEmpty) {
      return const Text('No medications found.');
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: medications.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final med = medications[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      med.medicationName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  if (med.hospiceCovered?.toLowerCase() == 'true')
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Covered',
                        style: TextStyle(
                          color: Color(0xFF166534),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Not Covered',
                        style: TextStyle(
                          color: Color(0xFF991B1B),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem('Current Cost', med.currentCost != null ? '\$${med.currentCost}' : '-'),
                  ),
                  Expanded(
                    child: _buildDetailItem('Alternative Cost', med.alternativeCost != null ? '\$${med.alternativeCost}' : '-'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(
                      'Monthly Savings',
                      med.monthlySavings != null ? '\$${med.monthlySavings}' : '-',
                      isPositive: (double.tryParse(med.monthlySavings ?? '0') ?? 0) > 0,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailItem(
                      'Yearly Savings',
                      med.yearlySavings != null ? '\$${med.yearlySavings}' : '-',
                      isPositive: (double.tryParse(med.yearlySavings ?? '0') ?? 0) > 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDetailItem('Alternative Medication', med.alternativeMedication ?? '-'),
              const SizedBox(height: 12),
              _buildDetailItem('Recommendation', med.recommendation ?? '-'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailItem(String label, String value, {bool isPositive = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: isPositive ? const Color(0xFF16A34A) : const Color(0xFF1E293B),
            fontWeight: isPositive ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
