import 'package:flutter/material.dart';

class BmiCalculator extends StatefulWidget {
  const BmiCalculator({super.key});

  @override
  State<BmiCalculator> createState() => _BmiCalculatorState();
}

class _BmiCalculatorState extends State<BmiCalculator> {

  final TextEditingController weightController = TextEditingController();
  String weightUnit = "kg"; 


  final TextEditingController heightController1 = TextEditingController(); 
  final TextEditingController heightController2 = TextEditingController(); 
  String heightUnit = "cm"; 

  double? bmiResult;
  String bmiCategory = "";
  Color bmiColor = Colors.grey;


  void normalizeInches() {
    if (heightUnit == "ft") {
      double inches = double.tryParse(heightController2.text) ?? 0;
      if (inches >= 12) {
        int extraFeet = (inches ~/ 12);
        double remainingInch = inches % 12;

        double feet = double.tryParse(heightController1.text) ?? 0;
        heightController1.text = (feet + extraFeet).toStringAsFixed(0);
        heightController2.text = remainingInch.toStringAsFixed(1);
      }
    }
  }

  
  double convertWeightToKg() {
    double w = double.tryParse(weightController.text) ?? 0;
    if (weightUnit == "kg") return w;
    return w * 0.45359237;   }

    double convertHeightToMeter() {
    double h1 = double.tryParse(heightController1.text) ?? 0;
    double h2 = double.tryParse(heightController2.text) ?? 0;

    if (heightUnit == "m") return h1;
    if (heightUnit == "cm") return h1 / 100;

    return ((h1 * 12) + h2) * 0.0254; 
  }

  
  void calculateBMI() {
    if (weightController.text.isEmpty ||
        heightController1.text.isEmpty ||
        (heightUnit == "ft" && heightController2.text.isEmpty)) {
      showMessage("Please enter all required fields");
      return;
    }

    double weightKg = convertWeightToKg();
    double heightM = convertHeightToMeter();

    if (weightKg <= 0 || heightM <= 0) {
      showMessage("Invalid values");
      return;
    }

    double bmi = weightKg / (heightM * heightM);

    setState(() {
      bmiResult = double.parse(bmi.toStringAsFixed(1));

      if (bmiResult! < 18.5) {
        bmiCategory = "Underweight";
        bmiColor = Colors.blue;
      } else if (bmiResult! < 25) {
        bmiCategory = "Normal";
        bmiColor = Colors.green;
      } else if (bmiResult! < 30) {
        bmiCategory = "Overweight";
        bmiColor = Colors.orange;
      } else {
        bmiCategory = "Obese";
        bmiColor = Colors.red;
      }
    });
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("BMI Calculator"),
      backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                       const Text("Weight"),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: "kg", label: Text("KG")),
                ButtonSegment(value: "lb", label: Text("LB")),
              ],
              selected: {weightUnit},
              onSelectionChanged: (value) {
                setState(() => weightUnit = value.first);
              },
            ),
            TextField(
              controller: weightController,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: "Enter weight"),
            ),
            const SizedBox(height: 20),

                       const Text("Height"),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: "m", label: Text("Meter")),
                ButtonSegment(value: "cm", label: Text("CM")),
                ButtonSegment(value: "ft", label: Text("Ft + In")),
              ],
              selected: {heightUnit},
              onSelectionChanged: (v) {
                setState(() => heightUnit = v.first);
              },
            ),

            const SizedBox(height: 10),

            if (heightUnit != "ft")
              TextField(
                controller: heightController1,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText:
                  "Enter height in ${heightUnit == "m" ? "meters" : "cm"}",
                ),
              ),

            if (heightUnit == "ft") ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: heightController1,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: "Feet"),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: TextField(
                      controller: heightController2,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: "Inches"),
                      onChanged: (_) => normalizeInches(),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 25),


            ElevatedButton(
              onPressed: calculateBMI,
              child: const Text("Calculate BMI"),
            ),
            const SizedBox(height: 20),

            if (bmiResult != null)
              Card(
                color: bmiColor.withOpacity(0.2),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Chip(
                        label: Text(
                          bmiCategory,
                          style: const TextStyle(fontSize: 18),
                        ),
                        backgroundColor: bmiColor,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "BMI: $bmiResult",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: bmiColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
