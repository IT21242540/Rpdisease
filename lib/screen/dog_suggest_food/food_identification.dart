// ignore_for_file: prefer_const_constructors

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rpskindisease/constants/api.dart';
import 'package:rpskindisease/constants/shared_preferences.dart';
import 'package:rpskindisease/utils/log_util.dart';
import 'package:rpskindisease/utils/navigation_utils.dart';
import 'package:rpskindisease/widgets/Drop_Down/drop_down.dart';
import 'package:rpskindisease/widgets/LoadingButton/loading_button.dart';
import 'package:rpskindisease/widgets/dialogs/app_alert_dialog.dart';
import 'package:rpskindisease/widgets/snakbar/snakbar.dart';
import 'package:rpskindisease/widgets/ui/image_source_sheet.dart';
import 'package:rpskindisease/widgets/ui/image_upload_card.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:rpskindisease/data/demo.dart';

class FoodIDentificationScreen extends StatefulWidget {
  final Map<String, dynamic> dogData; // Receive dog details

  const FoodIDentificationScreen({super.key, required this.dogData});

  @override
  State<FoodIDentificationScreen> createState() => _FoodIDentificationScreenState();
}

class _FoodIDentificationScreenState extends State<FoodIDentificationScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  String _loadingText = "Analyzing food image...";
  String? identifiedFood = "";
  String? dogDisease;
  final _formKeypopup = GlobalKey<FormState>();
  String? seletedDisease;

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  void _removeImage() {
    setState(() {
      _image = null;
    });
  }

  String _buildApiUrl(String endpointPath) {
    final String normalizedBaseUrl =
        ApiConfig.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final String normalizedPath = endpointPath.startsWith('/')
        ? endpointPath
        : '/$endpointPath';
    return "$normalizedBaseUrl$normalizedPath";
  }

  bool _isAllergicPrediction(String value) {
    final normalized = value.toLowerCase();
    return normalized.contains('allergic') && !normalized.contains('non');
  }

  String _normalizeDisease(String disease) {
    if (disease == "Hypersensitivity Allergic" ||
        disease == "Hypersensitivity Allergic Dermatosis" ||
        disease == "Hypersensitivity_allergic_dermatosis") {
      return "Hypersensitivity allergic dermatosis";
    } else if (disease == "Bacterial_dermatosis" ||
        disease == "Bacterial Dermatosis" ||
        disease == "Bacterial dermatosis") {
      return "Bacterial dermatosis";
    } else if (disease == "Fungal_infections" || disease == "Fungal Infections") {
      return "Fungal infections";
    }
    return disease;
  }

  String _normalizeFoodForSuggestion(String food) {
    final normalized = food.trim().toLowerCase();
    if (normalized == "rawfish") {
      return "Fish";
    }
    if (normalized == "egg_cleaned") {
      return "Rotti";
    }
    return food;
  }

  String _normalizeBreed(String breed) {
    final normalized = breed.trim().toLowerCase();
    if (normalized == "german shephered") {
      return "German Shepherd";
    }
    return breed.trim();
  }

  Map<String, dynamic>? _decodeJsonSafely(String rawBody) {
    try {
      return jsonDecode(rawBody) as Map<String, dynamic>;
    } catch (_) {
      // Backend may return non-standard JSON like NaN; sanitize and retry.
      final sanitized = rawBody.replaceAllMapped(
        RegExp(r':\s*NaN(?=\s*[,}\]])'),
        (match) => ': null',
      );
      try {
        return jsonDecode(sanitized) as Map<String, dynamic>;
      } catch (e, st) {
        AppLogger.error("Failed to decode JSON response: $e", st);
        return null;
      }
    }
  }

  Future<void> _runFoodApiFlow() async {
    if (_isLoading) return;
    if (_image == null) {
      showTopSnackBar(context, "Please Upload the Image!", Colors.redAccent);
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingText = "Analyzing food image...";
    });

    try {
      if (useDemoData) {
        await Future.delayed(Duration(milliseconds: demoDelayMs));
        final food = demoFoodPredictResponse["predicted_class"] ?? "Chicken";
        final allergy =
            demoPredictAllergyResponse["predicted_class"] ?? "Non allergic food";
        if (food.toString().toLowerCase() == "spam images") {
          showTopSnackBar(
              context,
              "Spam image detected. Please upload a valid food image.",
              Colors.redAccent);
          return;
        }
        if (_isAllergicPrediction(allergy.toString())) {
          showTopSnackBar(
              context, "This food is allergic for the pet.", Colors.redAccent);
          return;
        }
        identifiedFood = food.toString();
        showFoodSuggestionPopup(context, demoSuggestFoodResponse);
        return;
      }

      final String foodPredictUrl = _buildApiUrl("/thanushan/food-predict");
      final String suggestFoodUrl = _buildApiUrl("/thanushan/suggest-food");

      // Step 1: Food identification
      AppLogger.api("Step1 food-predict URL: $foodPredictUrl");
      final step1Request = http.MultipartRequest('POST', Uri.parse(foodPredictUrl));
      step1Request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          _image!.path,
          filename: path.basename(_image!.path),
        ),
      );
      final step1Response = await step1Request.send();
      final step1Body = await step1Response.stream.bytesToString();
      AppLogger.api("Step1 status: ${step1Response.statusCode}");
      AppLogger.api("Step1 response: $step1Body");
      if (step1Response.statusCode != 200) {
        showTopSnackBar(context, "Failed to analyze image.", Colors.redAccent);
        return;
      }

      final Map<String, dynamic> step1Data = jsonDecode(step1Body);
      final String predictedFood =
          (step1Data["predicted_class"] ?? "").toString().trim();
      if (predictedFood.isEmpty) {
        showTopSnackBar(context, "Failed to analyze image.", Colors.redAccent);
        return;
      }
      if (predictedFood.toLowerCase() == "spam images") {
        showTopSnackBar(context,
            "Spam image detected. Please upload a valid food image.", Colors.redAccent);
        return;
      }
      identifiedFood = predictedFood;

      // Step 2: Allergy detection
      setState(() {
        _loadingText = "Checking allergy status...";
      });
      final List<String> predictAllergyUrls = [
        "/thanushan/predict_allergy",
        "/thanushan/predict_allergy/",
        "/thanushan/predict-allergy",
        "/thanushan/predict-allergy/",
        "/predict_allergy",
        "/predict_allergy/",
        "/predict-allergy",
        "/predict-allergy/",
      ].map(_buildApiUrl).toList();

      AppLogger.api("Step2 predict_allergy URL candidates: $predictAllergyUrls");
      http.StreamedResponse step2Response;
      String step2Body = "";

      Future<http.StreamedResponse> sendStep2(String url) async {
        final req = http.MultipartRequest('POST', Uri.parse(url));
        req.files.add(
          await http.MultipartFile.fromPath(
            'file',
            _image!.path,
            filename: path.basename(_image!.path),
          ),
        );
        AppLogger.api(
            "Step2 sending same file: ${_image!.path} as field 'file'");
        return req.send();
      }

      step2Response =
          http.StreamedResponse(Stream.value(const <int>[]), 500);

      for (final url in predictAllergyUrls) {
        step2Response = await sendStep2(url);
        step2Body = await step2Response.stream.bytesToString();
        AppLogger.api(
            "Step2 attempt URL=$url status=${step2Response.statusCode}");
        AppLogger.api("Step2 attempt response: $step2Body");

        if (step2Response.statusCode == 200) {
          break;
        }
      }

      if (step2Response.statusCode != 200) {
        showTopSnackBar(
            context, "Unable to check allergy status.", Colors.redAccent);
        return;
      }
      final Map<String, dynamic> step2Data = jsonDecode(step2Body);
      final String allergyClass =
          (step2Data["predicted_class"] ?? "").toString().trim();
      if (allergyClass.isEmpty) {
        showTopSnackBar(
            context, "Unable to check allergy status.", Colors.redAccent);
        return;
      }
      if (_isAllergicPrediction(allergyClass)) {
        showErrorPopup(context, "This food is allergic for the pet.");
        return;
      }

      // Step 3: Food suggestion
      setState(() {
        _loadingText = "Generating food recommendation...";
      });
      String? storedDisease =
          await SharedPreferencesHelper.getString("local_storage_dog_disease");
      final String skinDisease =
          _normalizeDisease((storedDisease ?? "Healthy").toString());
      final String normalizedFood =
          _normalizeFoodForSuggestion((identifiedFood ?? "").toString());
      final String normalizedBreed =
          _normalizeBreed((widget.dogData["breed"] ?? "").toString());
      final Map<String, dynamic> requestBody = {
        "breed": normalizedBreed,
        "age": widget.dogData["age"],
        "weight": widget.dogData["weight"],
        "disease": skinDisease.isEmpty ? "Healthy" : skinDisease,
        "food": normalizedFood
      };
      AppLogger.api("Step3 suggest-food URL: $suggestFoodUrl");
      AppLogger.api("Step3 request: ${jsonEncode(requestBody)}");
      final response = await http.post(
        Uri.parse(suggestFoodUrl),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(requestBody),
      );
      AppLogger.api("Step3 status: ${response.statusCode}");
      AppLogger.api("Step3 response: ${response.body}");
      if (response.statusCode != 200) {
        showTopSnackBar(context, "Something went wrong. Please try again.",
            Colors.redAccent);
        return;
      }
      final Map<String, dynamic>? responseData =
          _decodeJsonSafely(response.body);
      if (responseData == null) {
        showTopSnackBar(context, "Something went wrong. Please try again.",
            Colors.redAccent);
        return;
      }
      showFoodSuggestionPopup(context, responseData);
    } catch (e, st) {
      AppLogger.error("Food API flow failed: $e", st);
      showTopSnackBar(
          context, "Something went wrong. Please try again.", Colors.redAccent);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadingText = "Analyzing food image...";
        });
      }
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food identification'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Check if a meal suits your dog',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Upload a clear photo of the food. We will identify it, check allergies, and suggest alternatives if needed.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              ImageUploadCard(
                image: _image,
                onTap: _showImagePickerOptions,
                onRemove: _removeImage,
                placeholderTitle: 'Add a food photo',
                placeholderSubtitle: 'Good lighting helps the model read ingredients',
              ),
              const SizedBox(height: 28),
              LoadingButton(
                isLoading: _isLoading,
                onPressed: _runFoodApiFlow,
                label: _isLoading ? _loadingText : 'Analyze food',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImagePickerOptions() {
    showImageSourceBottomSheet(
      context,
      title: 'Add a food photo',
      subtitle: 'Use your camera or pick from your gallery.',
      onCamera: () => _pickImage(ImageSource.camera),
      onGallery: () => _pickImage(ImageSource.gallery),
    );
  }

  void showErrorPopup(BuildContext context, String errorMessage) {
    final scheme = Theme.of(context).colorScheme;
    showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return AppAlertDialog(
          icon: Icon(
            Icons.error_outline_rounded,
            size: 36,
            color: scheme.error,
          ),
          iconColor: scheme.error,
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Warning',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Food type: ${identifiedFood.toString()}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          content: Text(
            errorMessage,
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void ShowPlacesPopUp(BuildContext parentcontext) async {
    showAppDialog(
      context: parentcontext,
      builder: (BuildContext context) {
        return AppAlertDialog(
          title: const Text('Show the relative places'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKeypopup,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomDropdown(
                    autovalidate: true,
                    labelText: "Disease",
                    hintText: "Choose one",
                    items: const [
                      "Bacterial dermatosis",
                      "Fungal infections",
                      "Hypersensitivity allergic dermatosis",
                      "Healthy"
                    ],
                    value: seletedDisease,
                    onChanged: (newValue) {
                      setState(() {
                        seletedDisease = newValue;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Disease is Required";
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (_formKeypopup.currentState!.validate()) {
                  showTopSnackBar(
                      parentcontext,
                      "Please use Submit to run food recommendation flow.",
                      Colors.orangeAccent);
                  popScreen(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void showFoodSuggestionPopup(
      BuildContext context, Map<String, dynamic> responseData) {
    final String suitableRaw = (responseData["Suitable"] ??
            responseData["suitable"] ??
            responseData["Suitable Food"] ??
            "")
        .toString();
    final bool isSuitable = suitableRaw.toLowerCase() == "yes" ||
        suitableRaw.toLowerCase() == "true";
    final String suggestedFood = (responseData["suggested_food"] ??
            responseData["food"] ??
            responseData["Food"] ??
            "")
        .toString();
    final String reason = (responseData["reason"] ?? responseData["Reason"] ?? "")
        .toString();
    final String alternativeFood = (responseData["suggested_food"] ??
            responseData["Alternative Food"] ??
            responseData["alternative_food"] ??
            "")
        .toString();
    showAppDialog(
      context: context,
      builder: (BuildContext context) {
        final scheme = Theme.of(context).colorScheme;
        return AppAlertDialog(
          icon: Icon(
            isSuitable ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
            size: 36,
            color: isSuitable ? scheme.tertiary : scheme.error,
          ),
          iconColor: isSuitable ? scheme.tertiary : scheme.error,
          title: Text(
            isSuitable ? 'Suitable food found' : 'Not suitable',
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isSuitable
                    ? 'This food is suitable for the pet.'
                    : 'This food is not suitable for the pet.',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              if (isSuitable && suggestedFood.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Food: $suggestedFood',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
              if (!isSuitable && alternativeFood.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Suggested food: $alternativeFood',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
              if (reason.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Reason: $reason',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                ),
              ]
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
