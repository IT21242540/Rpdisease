// ignore_for_file: prefer_const_constructors

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rpskindisease/constants/api.dart';
import 'package:rpskindisease/constants/shared_preferences.dart';
import 'package:rpskindisease/utils/log_util.dart';
import 'package:rpskindisease/utils/navigation_utils.dart';
import 'package:rpskindisease/utils/spacers/spacers.dart';
import 'package:rpskindisease/widgets/Drop_Down/drop_down.dart';
import 'package:rpskindisease/widgets/LoadingButton/loading_button.dart';
import 'package:rpskindisease/widgets/snakbar/snakbar.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: Text("Food Identification"),
      ),
      body: SafeArea(
          child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _showImagePickerOptions,
                child: Center(
                  child: Container(
                    width: 350,
                    height: 350,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: _image == null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Tap to Select Image"),
                                SizedBox(height: 10),
                                Icon(
                                  Icons.image,
                                  size: 50,
                                  color: Colors.grey[600],
                                ),
                              ],
                            ),
                          )
                        : Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  image: DecorationImage(
                                    image: FileImage(_image!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 5,
                                right: 5,
                                child: GestureDetector(
                                  onTap: _removeImage,
                                  child: CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.red,
                                    child: Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              ColumnSpacer(0.3),
              LoadingButton(
                isLoading: _isLoading,
                onPressed: () {
                  _runFoodApiFlow();
                  // _uploadSkinDiseasePrediction();
                  // if (_formKey.currentState!.validate()) {
                  //   signInUser(context);
                  // }
                },
                label: _isLoading ? _loadingText : 'Submit',
              ),
            ],
          ),
        ),
      )),
    );
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('Choose an option', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 20),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Select from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void showErrorPopup(BuildContext context, String errorMessage) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Column(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 60, // Centered error icon
              ),
              SizedBox(height: 10),
              Text(
                "Warning",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              ColumnSpacer(0.02),
              Text(
                "Food Type : ${identifiedFood.toString()}",
                style: TextStyle(fontSize: 15),
              )
            ],
          ),
          content: Text(
            errorMessage,
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void ShowPlacesPopUp(BuildContext parentcontext) async {
    showDialog(
      context: parentcontext,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Show The Relative Places"),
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
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (_formKeypopup.currentState!.validate()) {
                  showTopSnackBar(
                      parentcontext,
                      "Please use Submit to run food recommendation flow.",
                      Colors.orangeAccent);
                  // predictLocations();
                  popScreen(context);
                  // saveDogData(context);
                }
              },
              child: Text("Save"),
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
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Column(
            children: [
              Icon(
                isSuitable ? Icons.check_circle_outline : Icons.error_outline,
                color: isSuitable ? Colors.green : Colors.red,
                size: 60, // Centered icon
              ),
              SizedBox(height: 10),
              Text(
                isSuitable ? "Suitable Food Found" : "Not Suitable",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isSuitable
                    ? "This food is suitable for the pet."
                    : "This food is not suitable for the pet.",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              if (isSuitable && suggestedFood.isNotEmpty) ...[
                SizedBox(height: 8),
                Text("Food: $suggestedFood", textAlign: TextAlign.center),
              ],
              if (!isSuitable && alternativeFood.isNotEmpty) ...[
                SizedBox(height: 8),
                Text("Suggested food: $alternativeFood",
                    textAlign: TextAlign.center),
              ],
              if (reason.isNotEmpty) ...[
                SizedBox(height: 8),
                Text("Reason: $reason", textAlign: TextAlign.center),
              ]
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }
}
