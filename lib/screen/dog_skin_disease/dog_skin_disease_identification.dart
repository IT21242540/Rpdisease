// ignore_for_file: prefer_const_constructors, depend_on_referenced_packages, unnecessary_null_comparison

import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:rpskindisease/constants/api.dart';
import 'package:rpskindisease/data/demo.dart';
import 'package:rpskindisease/constants/shared_preferences.dart';
import 'package:rpskindisease/screen/dog_medicine_suggestion/dog_medicine_suggest.dart';
import 'package:rpskindisease/screen/dog_suggest_food/food_identification.dart';
import 'package:rpskindisease/utils/log_util.dart';
import 'package:rpskindisease/utils/spacers/spacers.dart';
import 'package:rpskindisease/widgets/AuthReusable/AuthReusable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rpskindisease/widgets/LoadingButton/loading_button.dart';
import 'package:rpskindisease/widgets/dialogs/app_alert_dialog.dart';
import 'package:rpskindisease/widgets/snakbar/snakbar.dart';
import 'package:rpskindisease/widgets/ui/image_source_sheet.dart';
import 'package:rpskindisease/widgets/ui/image_upload_card.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class DogSkinDiseaseIdentifyScreen extends StatefulWidget {
  const DogSkinDiseaseIdentifyScreen({super.key});

  @override
  State<DogSkinDiseaseIdentifyScreen> createState() =>
      _DogSkinDiseaseIdentifyScreenState();
}

class _DogSkinDiseaseIdentifyScreenState
    extends State<DogSkinDiseaseIdentifyScreen> {
  static const int _symptomsMinLength = 30;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _factorsControllers = TextEditingController();
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  final bool _useImageOnlyPredictionApi = true;

  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  bool _speechReady = false;
  bool _speechListen = false;

  bool isSuggestFood = false;

  @override
  void initState() {
    super.initState();
    _initVoiceFeatures();
  }

  @override
  void dispose() {
    _speechToText.stop();
    _flutterTts.stop();
    _factorsControllers.dispose();
    super.dispose();
  }

  Future<void> _initVoiceFeatures() async {
    try {
      _speechReady = await _speechToText.initialize(
        onStatus: (String status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _speechListen = false);
          }
        },
        onError: (SpeechRecognitionError error) {
          AppLogger.error('Speech recognition error: ${error.errorMsg}');
          if (mounted) setState(() => _speechListen = false);
        },
      );
      await _flutterTts.setLanguage('en-US');
    } on MissingPluginException catch (e, st) {
      AppLogger.warning(
        'speech_to_text / TTS native plugin not loaded. This usually means the app '
        'was hot-restarted after adding voice packages. Fix: stop the app, uninstall '
        'it from the device, run "flutter clean" then "flutter pub get", and run a '
        'full install again (do not rely on hot reload for new native plugins). $e',
      );
      AppLogger.error('Voice features init failed: $e', st);
      _speechReady = false;
    } catch (e, st) {
      AppLogger.error('Voice features init failed: $e', st);
      _speechReady = false;
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleSymptomVoiceInput() async {
    if (!_speechReady) {
      if (mounted) {
        showTopSnackBar(
          context,
          'Voice unavailable. Reinstall the app after flutter clean (hot reload cannot load new plugins), then allow microphone.',
          Colors.orange,
        );
      }
      return;
    }
    if (_speechListen) {
      await _speechToText.stop();
      if (mounted) setState(() => _speechListen = false);
      return;
    }
    setState(() => _speechListen = true);
    try {
      await _speechToText.listen(
        onResult: (SpeechRecognitionResult result) {
          if (!mounted || !result.finalResult) return;
          final spoken = result.recognizedWords.trim();
          if (spoken.isEmpty) return;
          final current = _factorsControllers.text.trimRight();
          final spacer = current.isEmpty ? '' : ' ';
          final updated = '$current$spacer$spoken';
          _factorsControllers.text = updated;
          _factorsControllers.selection =
              TextSelection.collapsed(offset: updated.length);
          setState(() {});
        },
        listenFor: const Duration(seconds: 45),
        pauseFor: const Duration(seconds: 5),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
    } catch (e, st) {
      AppLogger.error('Could not start voice input: $e', st);
      if (mounted) {
        setState(() => _speechListen = false);
        showTopSnackBar(
          context,
          'Could not start microphone. Check permissions and try again.',
          Colors.orange,
        );
      }
    }
  }

  Future<void> _speakText(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    try {
      await _flutterTts.stop();
      await _flutterTts.speak(trimmed);
    } catch (e, st) {
      AppLogger.error('TTS error: $e', st);
    }
  }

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

//! Upload Image as Base64 Format
  Future<void> _uploadSkinDiseasePrediction() async {
    if (_image == null) {
      showTopSnackBar(context, "Please Upload the Image!", Colors.redAccent);
      return;
    }
    final String symptoms = _factorsControllers.text.trim();

    setState(() {
      _isLoading = true;
    });

    if (useDemoData) {
      await Future.delayed(Duration(milliseconds: demoDelayMs));
      Map<String, dynamic> data = demoSkinDiseasePredictResponse;
      final String predictedDisease =
          (_useImageOnlyPredictionApi
                  ? data["image_prediction"]
                  : data["text_prediction"]) ??
              data["prediction"] ??
              "";
      await SharedPreferencesHelper.setString(
          "local_storage_dog_disease", predictedDisease);
      _showDiseaseDialog();
      setState(() => _isLoading = false);
      return;
    }

    try {
      http.Response? response;
      String? responseBody;
      int statusCode;
      if (_useImageOnlyPredictionApi) {
        final String predictImageUrl = _buildApiUrl("/jatheesan/predict-image");
        final request = http.MultipartRequest(
          'POST',
          Uri.parse(predictImageUrl),
        );
        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            _image!.path,
            filename: path.basename(_image!.path),
          ),
        );
        AppLogger.api("Calling skin image API: $predictImageUrl");

        var streamedResponse = await request.send();
        statusCode = streamedResponse.statusCode;
        responseBody = await streamedResponse.stream.bytesToString();

        // Some backends are configured with strict trailing slash routes.
        if (statusCode == 404) {
          final String retryUrl = _buildApiUrl("/jatheesan/predict-image/");
          AppLogger.warning(
              "Skin image API returned 404. Retrying with trailing slash: $retryUrl");
          final retryRequest = http.MultipartRequest(
            'POST',
            Uri.parse(retryUrl),
          );
          retryRequest.files.add(
            await http.MultipartFile.fromPath(
              'image',
              _image!.path,
              filename: path.basename(_image!.path),
            ),
          );
          streamedResponse = await retryRequest.send();
          statusCode = streamedResponse.statusCode;
          responseBody = await streamedResponse.stream.bytesToString();
        }
      } else {
        // Convert image to Base64
        List<int> imageBytes = await _image!.readAsBytes();
        String base64Image = base64Encode(imageBytes);
        final String imageDataUri = "data:image/jpeg;base64,$base64Image";

        Map<String, dynamic> requestBody = {
          "image": imageDataUri,
          "symptoms": symptoms,
        };

        final String predictTextUrl = _buildApiUrl("/jatheesan/predict-text");
        AppLogger.api("Calling skin text API: $predictTextUrl");
        response = await http.post(
          Uri.parse(predictTextUrl),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(requestBody),
        );
        statusCode = response.statusCode;
        responseBody = response.body;
      }

      if (statusCode == 200 && responseBody != null) {
        AppLogger.api("Skin prediction response: $responseBody");
        Map<String, dynamic> data = json.decode(responseBody);
        final String predictedDisease =
            (_useImageOnlyPredictionApi
                    ? data["image_prediction"]
                    : data["text_prediction"]) ??
                data["prediction"] ??
                "";
        final dynamic confidence = _useImageOnlyPredictionApi
            ? data["image_confidence"]
            : data["text_confidence"];
        AppLogger.success(
            "Skin prediction: $predictedDisease, confidence: ${confidence ?? "N/A"}");

        await SharedPreferencesHelper.setString(
            "local_storage_dog_disease", predictedDisease);
        _showDiseaseDialog();
      } else {
        AppLogger.warning(
            "Skin prediction failed. Status code: $statusCode");
      }
    } catch (e, st) {
      AppLogger.error("Error uploading image for skin prediction: $e", st);
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _showDiseaseDialog() async {
    String dogDisease =
        await SharedPreferencesHelper.getString("local_storage_dog_disease") ??
            "";
    showAppDialog(
      context: context,
      builder: (dialogContext) => AppAlertDialog(
        icon: const Icon(Icons.medical_information_rounded, size: 32),
        title: const Text('Your condition result'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    dogDisease,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: 'Read aloud (optional)',
                  onPressed: dogDisease.trim().isEmpty
                      ? null
                      : () => _speakText(dogDisease),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (mounted) {
                    _showPickerDialogOption();
                  }
                });
              },
              child: const Text('View next steps'),
            ),
          ],
        ),
      ),
    );
  }

  void _showImagePickerOptions() {
    showImageSourceBottomSheet(
      context,
      title: 'Add skin photo',
      subtitle: 'Capture the affected area or choose from your gallery.',
      onCamera: () => _pickImage(ImageSource.camera),
      onGallery: () => _pickImage(ImageSource.gallery),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skin condition check'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Photo + symptoms',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
            Text(
              'Upload a clear photo and describe symptoms in detail (at least $_symptomsMinLength characters). '
              'Optional: tap the mic to dictate.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
              const SizedBox(height: 18),
              ImageUploadCard(
                image: _image,
                onTap: _showImagePickerOptions,
                onRemove: _removeImage,
                placeholderTitle: 'Add a skin photo',
                placeholderSubtitle: 'Fill the frame with the affected area',
              ),
              ColumnSpacer(0.03),
              CustomTextFormField(
                maxLines: 4,
                autovalidate: true,
                hintText: 'e.g. red patches on belly, scratching for 3 days…',
                controller: _factorsControllers,
                labelText: 'Symptoms & notes',
                obscure: false,
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isEmpty) {
                    return 'Add symptom details';
                  }
                  if (v.length < _symptomsMinLength) {
                    return 'Enter at least $_symptomsMinLength characters (${v.length}/$_symptomsMinLength)';
                  }
                  return null;
                },
                suffixIcon: IconButton(
                  tooltip:
                      _speechListen ? 'Stop dictation' : 'Dictate notes (optional)',
                  onPressed: _toggleSymptomVoiceInput,
                  icon: Icon(
                    _speechListen ? Icons.stop_circle_rounded : Icons.mic_rounded,
                    color: _speechListen
                        ? scheme.error
                        : (_speechReady
                            ? scheme.primary
                            : scheme.onSurfaceVariant.withOpacity(0.45)),
                  ),
                ),
              ),
              ColumnSpacer(0.03),
              LoadingButton(
                isLoading: _isLoading,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) {
                    return;
                  }
                  _uploadSkinDiseasePrediction();
                },
                label: 'Analyze',
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

//! Go to Mikki or Jumpu POP up

  void _showPickerDialogOption() {
    showAppDialog(
      context: context,
      builder: (dialogContext) => AppAlertDialog(
        title: const Text('What would you like to do?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.medication_rounded),
              title: const Text('Suggest medicine'),
              onTap: () {
                Navigator.pop(dialogContext);
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (mounted) {
                    setState(() {
                      isSuggestFood = false;
                    });
                    showDogSelectionPopup(context);
                  }
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.restaurant_rounded),
              title: const Text('Analyze food suitability'),
              onTap: () {
                Navigator.pop(dialogContext);
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (mounted) {
                    setState(() {
                      isSuggestFood = true;
                    });
                    showDogSelectionPopup(context);
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  //mikki Popup1

  //! Mikki API

  void showDogSelectionPopup(BuildContext context) async {
    List<Map<String, dynamic>> dogs;
    if (useDemoData) {
      await Future.delayed(Duration(milliseconds: demoDelayMs));
      dogs = demoDogsList.map((d) => {"id": d["id"], "name": d["name"]}).toList();
    } else {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      QuerySnapshot snapshot = await firestore
          .collection("users")
          .doc(user.uid)
          .collection("dogs")
          .get();
      dogs = snapshot.docs
          .map((doc) => {"id": doc.id, "name": doc["name"]})
          .toList();
    }

    showAppDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AppAlertDialog(
          title: const Text('Select your dog'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: dogs.map((dog) {
              return ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.pets_rounded),
                ),
                title: Text(dog["name"] as String),
                onTap: () {
                  Navigator.pop(dialogContext);
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (mounted) {
                      fetchDogDetailsAndNavigate(context, dog["id"].toString());
                    }
                  });
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void fetchDogDetailsAndNavigate(BuildContext context, String dogId) async {
    if (useDemoData) {
      Map<String, dynamic>? dogData;
      try {
        dogData = demoDogsList.firstWhere((d) => d["id"] == dogId);
      } catch (_) {
        dogData = demoDogsList.isNotEmpty ? demoDogsList.first : null;
      }
      if (dogData != null) {
        if (isSuggestFood) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FoodIDentificationScreen(dogData: dogData!),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DogMediceSuggestion(dogData: dogData!),
            ),
          );
        }
      } else {
        showTopSnackBar(context, "Dog not found!", Colors.redAccent);
      }
      return;
    }

    FirebaseFirestore firestore = FirebaseFirestore.instance;
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    DocumentSnapshot doc = await firestore
        .collection("users")
        .doc(user.uid)
        .collection("dogs")
        .doc(dogId)
        .get();

    if (doc.exists) {
      Map<String, dynamic> dogData = doc.data() as Map<String, dynamic>;
      dogData["id"] = doc.id;

      if (isSuggestFood) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FoodIDentificationScreen(dogData: dogData),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DogMediceSuggestion(dogData: dogData),
          ),
        );
      }
    } else {
      showTopSnackBar(context, "Dog not found!", Colors.redAccent);
    }
  }
}
