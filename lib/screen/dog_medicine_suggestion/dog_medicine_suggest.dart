import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:rpskindisease/constants/api.dart';
import 'package:rpskindisease/constants/shared_preferences.dart';
import 'package:rpskindisease/utils/log_util.dart';
import 'package:rpskindisease/utils/navigation_utils.dart';
import 'package:rpskindisease/utils/spacers/spacers.dart';
import 'package:rpskindisease/widgets/AuthReusable/AuthReusable.dart';
import 'package:rpskindisease/widgets/dialogs/app_alert_dialog.dart';
import 'package:rpskindisease/widgets/Drop_Down/drop_down.dart';
import 'package:rpskindisease/widgets/LoadingButton/loading_button.dart';
import 'package:rpskindisease/widgets/loader/custom_loader.dart';
import 'package:http/http.dart' as http;
import 'package:rpskindisease/data/demo.dart';

class DogMediceSuggestion extends StatefulWidget {
  final Map<String, dynamic> dogData; // Receive dog details

  const DogMediceSuggestion({super.key, required this.dogData});

  @override
  State<DogMediceSuggestion> createState() => _DogMediceSuggestionState();
}

class _DogMediceSuggestionState extends State<DogMediceSuggestion> {
  final _formKey = GlobalKey<FormState>();
  final _formKeypopup = GlobalKey<FormState>();

  TextEditingController ageController = TextEditingController();
  TextEditingController weightController = TextEditingController();
  TextEditingController breedController = TextEditingController();
  TextEditingController diseaseController = TextEditingController();

  String? currentMedication;
  String? lifeStyle;
  String? environmentTemperature;
  String? vaccinationStatus;
  String? livingCondition;
  String? stage;
  String? dropdownDisease;
  String? location;
  String? month;
  List<dynamic> conventionalTreatment = [];
  List<dynamic> naturalRemedies = [];

  bool _isLoading = false;
  bool _isPlacesLoading = false;
  bool _isPlacesLoaderVisible = false;

  String dogDisease = "";

  String _buildApiUrl(String endpointPath) {
    final String normalizedBaseUrl =
        ApiConfig.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final String normalizedPath = endpointPath.startsWith('/')
        ? endpointPath
        : '/$endpointPath';
    return "$normalizedBaseUrl$normalizedPath";
  }

  @override
  void initState() {
    super.initState();
    ageController.text = widget.dogData["age"].toString();
    weightController.text = widget.dogData["weight"].toString();
    breedController.text = widget.dogData["breed"].toString();

    _loadDogDisease();
  }

  Future<void> _loadDogDisease() async {
    String? storedDisease =
        await SharedPreferencesHelper.getString("local_storage_dog_disease");

    if (mounted) {
      setState(() {
        if (storedDisease == "Hypersensitivity Allergic") {
          dogDisease = "Hypersensitivity Allergic Dermatosis";
          printLog(dogDisease);
        } else {
          dogDisease = storedDisease ?? "";
        }
      });
    }
    diseaseController.text = dogDisease.toString();
  }

  @override
  Widget build(BuildContext context) {
    // // print(widget.dogData["age"]);
    // ageController.text = widget.dogData["age"].toString();
    // weightController.text = widget.dogData["weight"].toString();
    // breedController.text = widget.dogData["breed"].toString();
    // diseaseController.text = widget.dogData["breed"].toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Suggest Medicine For Your Dog"),
      ),
      body: SafeArea(
          child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 35),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                CustomTextFormField(
                  readOnly: true,
                  autovalidate: true,
                  controller: ageController,
                  labelText: "Age",
                  obscure: false,
                  textInputType: TextInputType.number,
                ),
                const ColumnSpacer(0.01),
                CustomTextFormField(
                  readOnly: true,
                  autovalidate: true,
                  controller: weightController,
                  labelText: "Weight",
                  obscure: false,
                  textInputType: TextInputType.number,
                ),
                const ColumnSpacer(0.01),
                CustomTextFormField(
                  readOnly: true,
                  autovalidate: true,
                  controller: breedController,
                  labelText: "Breed",
                  obscure: false,
                  textInputType: TextInputType.number,
                ),
                const ColumnSpacer(0.01),
                dogDisease == ""
                    ? CustomDropdown(
                        autovalidate: true,
                        labelText: "Disease",
                        hintText: "Choose one",
                        items: const [
                          "Staph Infection",
                          "Bacterial Dermatosis",
                          "Fungal Infections",
                          "Hypersensitivity Allergic Dermatosis"
                        ],
                        value: dropdownDisease,
                        onChanged: (newValue) {
                          setState(() {
                            dropdownDisease = newValue;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Disease  is Required";
                          }
                          return null;
                        },
                      )
                    : CustomTextFormField(
                        readOnly: true,
                        autovalidate: true,
                        controller: diseaseController,
                        labelText: "Disease",
                        obscure: false,
                        textInputType: TextInputType.number,
                      ),
                const ColumnSpacer(0.01),
                CustomDropdown(
                  autovalidate: true,
                  labelText: "Current Medication",
                  hintText: "Choose one",
                  items: const [
                    "None",
                    "Antihistamines",
                    "Heartworm" "Preventative",
                    "Insulin",
                    "Beta-blockers"
                  ],
                  value: currentMedication,
                  onChanged: (newValue) {
                    setState(() {
                      currentMedication = newValue;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Current Medication is Required";
                    }
                    return null;
                  },
                ),
                const ColumnSpacer(0.01),
                CustomDropdown(
                  autovalidate: true,
                  labelText: "LifeStyle",
                  hintText: "Choose one",
                  items: const ["Active", "Indoor", "Outdoor"],
                  value: lifeStyle,
                  onChanged: (newValue) {
                    setState(() {
                      lifeStyle = newValue;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "LifeStyle is Required";
                    }
                    return null;
                  },
                ),
                const ColumnSpacer(0.01),
                CustomDropdown(
                  autovalidate: true,
                  labelText: "Environment Temperature",
                  hintText: "Choose one",
                  items: const ["Temperate", "Wet", "Dry", "Cold", "Humid"],
                  value: environmentTemperature,
                  onChanged: (newValue) {
                    setState(() {
                      environmentTemperature = newValue;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Environment Temperature is Required";
                    }
                    return null;
                  },
                ),
                const ColumnSpacer(0.01),
                CustomDropdown(
                  autovalidate: true,
                  labelText: "Vaccination Status",
                  hintText: "Choose one",
                  items: const ["Not Up-to-date", "Up-to-date"],
                  value: vaccinationStatus,
                  onChanged: (newValue) {
                    setState(() {
                      vaccinationStatus = newValue;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Vaccination Status is Required";
                    }
                    return null;
                  },
                ),
                const ColumnSpacer(0.01),
                CustomDropdown(
                  autovalidate: true,
                  labelText: "Living Condition",
                  hintText: "Choose one",
                  items: const ["Multi-pet", "Single-pet"],
                  value: livingCondition,
                  onChanged: (newValue) {
                    setState(() {
                      livingCondition = newValue;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Living Condition is Required";
                    }
                    return null;
                  },
                ),
                const ColumnSpacer(0.01),
                CustomDropdown(
                  autovalidate: true,
                  labelText: "Stage",
                  hintText: "Choose one",
                  items: const ["Severe", "Initial"],
                  value: stage,
                  onChanged: (newValue) {
                    setState(() {
                      stage = newValue;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Stage is Required";
                    }
                    return null;
                  },
                ),
                const ColumnSpacer(0.03),
                LoadingButton(
                  isLoading: _isLoading,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      sendDogData();
                    }
                    // _uploadSkinDiseasePrediction();
                    // _showPickerDialogOption();
                    // if (_formKey.currentState!.validate()) {
                    //   signInUser(context);
                    // }
                  },
                  label: 'Submit',
                )
              ],
            ),
          ),
        ),
      )),
    );
  }

  //! Mikk API Call

  Future<void> sendDogData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (useDemoData) {
        await Future.delayed(Duration(milliseconds: demoDelayMs));
        var responseData = demoSuggestMedicineResponse;
        if (responseData["predicted_conventional_treatment"] is String) {
          conventionalTreatment = [
            responseData["predicted_conventional_treatment"]
          ];
        } else {
          conventionalTreatment = List<dynamic>.from(
              responseData["predicted_conventional_treatment"]);
        }
        naturalRemedies =
            List<dynamic>.from(responseData["predicted_natural_remedies"]);
        AppLogger.success(
            "Demo medicine suggestion loaded. treatments: ${conventionalTreatment.length}, remedies: ${naturalRemedies.length}");
        showMedicinePopup(context, conventionalTreatment, naturalRemedies);
        return;
      }

      final String apiUrl = _buildApiUrl("/mikshan/suggest-medicine");
      final num ageValue = num.tryParse(ageController.text.trim()) ?? 0;
      final num weightValue = num.tryParse(weightController.text.trim()) ?? 0;
      Map<String, dynamic> requestBody = {
        "Age": ageValue,
        "Weight": weightValue,
        "Breed": breedController.text.trim(),
        "Current Medications": currentMedication.toString(),
        "Lifestyle": lifeStyle.toString(),
        "Environment": environmentTemperature.toString(),
        "Vaccination Status": vaccinationStatus.toString(),
        "Living Conditions": livingCondition.toString(),
        "Disease": dogDisease == "" ? dropdownDisease : dogDisease,
        "Stage": stage.toString()
      };

      AppLogger.api("Calling suggest medicine API: $apiUrl");
      AppLogger.api("Suggest medicine request body: ${jsonEncode(requestBody)}");

      var response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(requestBody),
      );

      AppLogger.api("Suggest medicine status: ${response.statusCode}");
      AppLogger.api("Suggest medicine response: ${response.body}");

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        final dynamic treatmentsRaw =
            responseData["predicted_conventional_treatment"];
        if (treatmentsRaw is String) {
          conventionalTreatment = [treatmentsRaw];
        } else if (treatmentsRaw is List) {
          conventionalTreatment = List<dynamic>.from(treatmentsRaw);
        } else {
          conventionalTreatment = [];
        }

        naturalRemedies = responseData["predicted_natural_remedies"] is List
            ? List<dynamic>.from(responseData["predicted_natural_remedies"])
            : [];

        AppLogger.success(
            "Medicine suggestion loaded. treatments: ${conventionalTreatment.length}, remedies: ${naturalRemedies.length}");
        showMedicinePopup(context, conventionalTreatment, naturalRemedies);
      } else {
        AppLogger.warning(
            "Suggest medicine failed. Status: ${response.statusCode}");
      }
    } catch (e, st) {
      AppLogger.error("Suggest medicine error: $e", st);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> predictLocations() async {
    setState(() {
      _isPlacesLoading = true;
    });
    _showPlacesLoader();
    Map<String, dynamic>? placesResponseData;
    try {
      if (useDemoData) {
        await Future.delayed(Duration(milliseconds: demoDelayMs));
        placesResponseData = demoPredictBusinessResponse;
        return;
      }

      final String predictBusinessUrl = _buildApiUrl("/mikshan/predict_business");
      final Map<String, dynamic> requestBody = {
        "location": location,
        "month": month,
        "medicines": conventionalTreatment,
        "remedies": naturalRemedies
      };

      AppLogger.api("Calling predict business API: $predictBusinessUrl");
      AppLogger.api("Predict business request body: ${jsonEncode(requestBody)}");

      var response = await http.post(
        Uri.parse(predictBusinessUrl),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(requestBody),
      );

      AppLogger.api("Predict business status: ${response.statusCode}");
      AppLogger.api("Predict business response: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        AppLogger.success(
            "Predict business success. matches: ${(responseData["majority_matches"] as List?)?.length ?? 0}");
        placesResponseData = responseData;
      } else {
        AppLogger.warning(
            "Predict business failed. Status: ${response.statusCode}");
      }
    } catch (e, st) {
      AppLogger.error("Predict business error: $e", st);
    } finally {
      _hidePlacesLoader();
      if (mounted) {
        setState(() {
          _isPlacesLoading = false;
        });
        if (placesResponseData != null) {
          showShopResultsPopup(context, placesResponseData);
        }
      }
    }
  }

  void _showPlacesLoader() {
    if (!mounted) return;
    _isPlacesLoaderVisible = true;
    showAppDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AppLoadingDialog(
        message: 'Finding places…',
        child: CustomWaveLoader(size: 28),
      ),
    );
  }

  void _hidePlacesLoader() {
    if (!mounted || !_isPlacesLoaderVisible) return;
    Navigator.of(context, rootNavigator: true).pop();
    _isPlacesLoaderVisible = false;
  }

//! Show POP UPSS
  void showMedicinePopup(
      BuildContext context, List<dynamic> treatments, List<dynamic> remedies) {
    showAppDialog(
      context: context,
      builder: (dialogCtx) {
        return AppAlertDialog(
          title: const Text('Recommended treatment'),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Conventional treatment',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              ...treatments.map((treatment) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $treatment'),
                  )),
              const SizedBox(height: 14),
              const Text(
                'Natural remedies',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              ...remedies.map((remedy) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $remedy'),
                  )),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () {
                popScreen(dialogCtx);
                ShowPlacesPopUp(context);
              },
              child: const Text('View places'),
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
          title: const Text('Shop locations'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKeypopup,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomDropdown(
                    autovalidate: true,
                    labelText: "Location",
                    hintText: "Choose one",
                    items: const [
                      "Jaffna",
                      "Kilinochchi",
                      "Mannar",
                      "Mullaitivu",
                      "Vavuniya"
                    ],
                    value: location,
                    onChanged: (newValue) {
                      setState(() {
                        location = newValue;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "location is Required";
                      }
                      return null;
                    },
                  ),
                  ColumnSpacer(0.02),
                  CustomDropdown(
                    autovalidate: true,
                    labelText: "Month",
                    hintText: "Choose one",
                    items: const [
                      "January",
                      "February",
                      "March",
                      "April",
                      "May",
                      "June",
                      "July",
                      "August",
                      "September",
                      "October",
                      "November",
                      "December"
                    ],
                    value: month,
                    onChanged: (newValue) {
                      setState(() {
                        month = newValue;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "month is Required";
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
              onPressed: _isPlacesLoading
                  ? null
                  : () async {
                      if (_formKeypopup.currentState!.validate()) {
                        Navigator.pop(context);
                        await predictLocations();
                      }
                    },
              child: _isPlacesLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void showShopResultsPopup(
      BuildContext context, Map<String, dynamic> responseData) {
    List<dynamic> majorityMatches = responseData["majority_matches"];
    List<dynamic> missingItems = responseData["missing_items"];

    showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return AppAlertDialog(
          title: const Text('Shop availability'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 Best Match Section
                Text("🏆 Best Match:",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(responseData["best_match"],
                    style: TextStyle(color: Colors.blue)),
                SizedBox(height: 10),

                // 🔹 Majority Matches Section
                Text("🏪 Majority Matches:",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                ...majorityMatches.map((shop) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("🏠 ${shop["business"]}",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text("📍 Address: ${shop["address"]}"),
                        Text(
                            "🛒 Available Items: ${shop["available_items"].join(', ')}"),
                        Text("🔢 Stock Score: ${shop["stock_priority_score"]}"),
                        Divider(),
                      ],
                    )),

                SizedBox(height: 10),

                // 🔹 Missing Items Section
                if (missingItems.isNotEmpty) ...[
                  Text("⚠️ Missing Items:",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.red)),
                  Text(missingItems.join(', ')),
                ]
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
