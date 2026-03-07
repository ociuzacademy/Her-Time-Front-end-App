import 'dart:convert';

UserResponseModel userResponseModelFromJson(String str) =>
    UserResponseModel.fromJson(json.decode(str));

String userResponseModelToJson(UserResponseModel data) =>
    json.encode(data.toJson());

class UserResponseModel {
  final String status;
  final int userId;
  final int predictionId;
  final String user;
  final String result;
  final ValuesModel values;
  final double age;
  final double weight;
  final double height;
  final double bmi;
  final String fastFoodConsumption;
  final String bloodGroup;
  final String cycleRegularity;
  final String hairGrowth;
  final String acne;
  final String moodSwings;
  final String skinDarkening;

  UserResponseModel({
    required this.status,
    required this.userId,
    required this.predictionId,
    required this.user,
    required this.result,
    required this.values,
    required this.age,
    required this.weight,
    required this.height,
    required this.bmi,
    required this.fastFoodConsumption,
    required this.bloodGroup,
    required this.cycleRegularity,
    required this.hairGrowth,
    required this.acne,
    required this.moodSwings,
    required this.skinDarkening,
  });

factory UserResponseModel.fromJson(Map<String, dynamic> json) {
  final inputs = json["user_inputs"] as Map<String, dynamic>;

  return UserResponseModel(
    status: json["status"],
    userId: json["user_id"],
    predictionId: json["prediction_id"],
    user: json["user_name"] ?? "",
    result: json["result"],

    values: ValuesModel.fromJson(json["extracted_pdf_values"]),

    age: (inputs["Age"] as num).toDouble(),
    weight: (inputs["Weight"] as num).toDouble(),
    height: (inputs["Height"] as num).toDouble(),
    bmi: (inputs["BMI"] as num).toDouble(),

    fastFoodConsumption: inputs["Fast_Food_Consumption"].toString(),
    bloodGroup: inputs["Blood_Group"].toString(),
    cycleRegularity: inputs["Cycle_Regularity"].toString(),
    hairGrowth: inputs["Hair_Growth"].toString(),
    acne: inputs["Acne"].toString(),
    moodSwings: inputs["Mood_Swings"].toString(),
    skinDarkening: inputs["Skin_Darkening"].toString(),
  );
}



  Map<String, dynamic> toJson() => {
        "status": status,
        "user_id": userId,
        "prediction_id": predictionId,
        "user": user,
        "result": result,
        "values": values.toJson(),
        "age": age,
        "weight": weight,
        "height": height,
        "bmi": bmi,
        "fast_food_consumption": fastFoodConsumption,
        "blood_group": bloodGroup,
        "cycle_regularity": cycleRegularity,
        "hair_growth": hairGrowth,
        "acne": acne,
        "mood_swings": moodSwings,
        "skin_darkening": skinDarkening,
      };
}

class ValuesModel {
  final double tsh;
  final double vitaminD;
  final double glucose;
  final double lh;
  final double fsh;
  final double prolactin;
  final double testosterone;
  final double hemoglobin;

  ValuesModel({
    required this.tsh,
    required this.vitaminD,
    required this.glucose,
    required this.lh,
    required this.fsh,
    required this.prolactin,
    required this.testosterone,
    required this.hemoglobin,
  });

  factory ValuesModel.fromJson(Map<String, dynamic> json) => ValuesModel(
        tsh: (json["TSH"] as num).toDouble(),
        vitaminD: (json["VitaminD"] as num).toDouble(),
        glucose: (json["Glucose"] as num).toDouble(),
        lh: (json["LH"] as num).toDouble(),
        fsh: (json["FSH"] as num).toDouble(),
        prolactin: (json["Prolactin"] as num).toDouble(),
        testosterone: (json["Testosterone"] as num).toDouble(),
        hemoglobin: (json["Hemoglobin"] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "TSH": tsh,
        "VitaminD": vitaminD,
        "Glucose": glucose,
        "LH": lh,
        "FSH": fsh,
        "Prolactin": prolactin,
        "Testosterone": testosterone,
        "Hemoglobin": hemoglobin,
      };
}
