import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../data/models/admission_decision_request_model.dart';
import '../../../data/models/admission_decision_response_model.dart';
import '../../../routes/app_routes.dart';

class AdmissionDecisionController extends GetxController {
  // Tabs (Upload vs Manual)
  var isUploadTab = true.obs;

  // File Upload State
  var selectedFiles = <File>[].obs;

  // Manual Entry State
  var manualMedications = <AdmissionDecisionMedicationRequest>[].obs;
  
  // Form controllers for manual entry
  final manualNameController = TextEditingController();
  final manualStrengthController = TextEditingController();
  final manualRouteController = TextEditingController();

  // Loading and Error State
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // Result State
  var analysisResult = Rxn<AdmissionDecisionResponseModel>();

  @override
  void onClose() {
    manualNameController.dispose();
    manualStrengthController.dispose();
    manualRouteController.dispose();
    super.onClose();
  }

  void switchTab(bool isUpload) {
    isUploadTab.value = isUpload;
  }

  // --- Upload Methods ---
  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'heic'],
      allowMultiple: true,
    );

    if (result != null) {
      for (var file in result.files) {
        if (file.path != null) {
          selectedFiles.add(File(file.path!));
        }
      }
    }
  }

  Future<void> takePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      selectedFiles.add(File(image.path));
    }
  }

  Future<void> pickGallery() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    for (var image in images) {
      selectedFiles.add(File(image.path));
    }
  }

  void removeFile(int index) {
    selectedFiles.removeAt(index);
  }

  Future<void> analyzePrescription() async {
    if (selectedFiles.isEmpty) {
      Get.snackbar('Error', 'Please select at least one file first.');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiClient.instance.postMultipart(
        ApiEndpoints.admissionDecisionUpload,
        files: {'files': selectedFiles.toList()},
      );

      _handleSuccessResponse(response.data);
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Error', 'Failed to analyze prescription.');
    } finally {
      isLoading.value = false;
    }
  }

  // --- Manual Entry Methods ---
  void addManualMedication() {
    if (manualNameController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter a medication name.');
      return;
    }

    manualMedications.add(
      AdmissionDecisionMedicationRequest(
        medicationName: manualNameController.text,
        strength: manualStrengthController.text,
        route: manualRouteController.text,
      ),
    );

    manualNameController.clear();
    manualStrengthController.clear();
    manualRouteController.clear();
  }

  void removeManualMedication(int index) {
    manualMedications.removeAt(index);
  }

  Future<void> analyzeManualMedications() async {
    if (manualMedications.isEmpty) {
      Get.snackbar('Error', 'Please add at least one medication.');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final requestBody = AdmissionDecisionRequestModel(
        medications: manualMedications.toList(),
      ).toJson();

      final response = await ApiClient.instance.post(
        ApiEndpoints.admissionDecisionAnalyze,
        body: requestBody,
      );

      _handleSuccessResponse(response.data);
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Error', 'Failed to analyze medications.');
    } finally {
      isLoading.value = false;
    }
  }

  void _handleSuccessResponse(dynamic data) {
    if (data != null) {
      // Handling common wrapper object like data['data']
      final jsonMap = data['data'] ?? data;
      analysisResult.value = AdmissionDecisionResponseModel.fromJson(jsonMap);
      Get.toNamed(AppRoutes.admissionDecisionResults);
    } else {
      Get.snackbar('Error', 'Invalid response from server.');
    }
  }
}
