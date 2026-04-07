import 'package:flutter/material.dart';

void main() => runApp(SolarApp());

class SolarApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SolarPage(),
    );
  }
}

class SolarPage extends StatefulWidget {
  @override
  _SolarPageState createState() => _SolarPageState();
}

class _SolarPageState extends State<SolarPage> {
  final pcCtrl = TextEditingController();
  final sigma1Ctrl = TextEditingController();
  final sigma2Ctrl = TextEditingController();
  final priceCtrl = TextEditingController();

  SolarResult? result;

  double parse(TextEditingController c) =>
      double.tryParse(c.text) ?? 0;

  void calculate() {
    double pc = parse(pcCtrl);
    double sigma1 = parse(sigma1Ctrl);
    double sigma2 = parse(sigma2Ctrl);
    double price = parse(priceCtrl);

    setState(() {
      result = SolarCalculator.calculate(
        pc,
        sigma1,
        sigma2,
        price,
      );
    });
  }

  Widget input(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget resultBlock() {
    if (result == null) return SizedBox();

    return Container(
      margin: EdgeInsets.only(top: 15),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Color(0xFFFFE4EC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text("ДО підвищення якості системи прогнозування:",
              style: TextStyle(fontWeight: FontWeight.bold)),

          SizedBox(height: 8),
          Text("Частина без небалансів: ${result!.beforeShare}%"),
          Text("Енергія без небалансів: ${result!.beforeW1} МВт·год"),
          Text("Енергія з небалансами: ${result!.beforeW2} МВт·год"),
          Text("Прибуток: ${result!.beforeProfit} тис. грн"),
          Text("Штрафи: ${result!.beforePenalty} тис. грн"),
          Text("Фінансовий результат: ${result!.beforeResult} тис. грн"),

          SizedBox(height: 15),

          Text("ПІСЛЯ підвищення якості системи прогнозування:",
              style: TextStyle(fontWeight: FontWeight.bold)),

          SizedBox(height: 8),
          Text("Частина без небалансів: ${result!.afterShare}%"),
          Text("Енергія без небалансів: ${result!.afterW3} МВт·год"),
          Text("Енергія з небалансом: ${result!.afterW4} МВт·год"),
          Text("Прибуток: ${result!.afterProfit} тис. грн"),
          Text("Штрафи: ${result!.afterPenalty} тис. грн"),
          Text("Фінансовий результат: ${result!.afterResult} тис. грн"),

          SizedBox(height: 15),

          Text("Економічний ефект від покращення прогнозування:",
              style: TextStyle(fontWeight: FontWeight.bold)),

          Text("${result!.effect} тис. грн"),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE4EC), Color(0xFFFFD6E7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(20),
              constraints: BoxConstraints(maxWidth: 500),
              decoration: BoxDecoration(
                color: Color(0xFFFFF0F6),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 20,
                    color: Colors.black12,
                  )
                ],
              ),
              child: Column(
                children: [
                  Text(
                    "Калькулятор прибутку СЕС",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD63384),
                    ),
                  ),
                  SizedBox(height: 20),

                  input("Pc (МВт)", pcCtrl),
                  SizedBox(height: 10),
                  input("σ₁", sigma1Ctrl),
                  SizedBox(height: 10),
                  input("σ₂", sigma2Ctrl),
                  SizedBox(height: 10),
                  input("Ціна (грн/кВт·год)", priceCtrl),

                  SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: calculate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFF69B4),
                        padding: EdgeInsets.all(12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text("Розрахувати"),
                    ),
                  ),

                  resultBlock(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SolarResult {
  final String beforeShare;
  final String beforeW1;
  final String beforeW2;
  final String beforeProfit;
  final String beforePenalty;
  final String beforeResult;

  final String afterShare;
  final String afterW3;
  final String afterW4;
  final String afterProfit;
  final String afterPenalty;
  final String afterResult;

  final String effect;

  SolarResult({
    required this.beforeShare,
    required this.beforeW1,
    required this.beforeW2,
    required this.beforeProfit,
    required this.beforePenalty,
    required this.beforeResult,
    required this.afterShare,
    required this.afterW3,
    required this.afterW4,
    required this.afterProfit,
    required this.afterPenalty,
    required this.afterResult,
    required this.effect,
  });
}

class SolarCalculator {

  static SolarResult calculate(
      double pc,
      double sigma1,
      double sigma2,
      double price,
      ) {

    // ---------- ДО ----------
    double share1 = 0.2;

    double w1 = pc * 24 * share1;
    double w2 = pc * 24 * (1 - share1);

    double profit1 = w1 * price;
    double penalty1 = w2 * price;

    double result1 = profit1 - penalty1;

    // ---------- ПІСЛЯ ----------
    double share2 = 0.68;

    double w3 = pc * 24 * share2;
    double w4 = pc * 24 * (1 - share2);

    double profit2 = w3 * price;
    double penalty2 = w4 * price;

    double result2 = profit2 - penalty2;

    // економічний ефект
    double effect = result2 - result1;

    return SolarResult(
      beforeShare: (share1 * 100).toStringAsFixed(0),
      beforeW1: w1.toStringAsFixed(1),
      beforeW2: w2.toStringAsFixed(1),
      beforeProfit: profit1.toStringAsFixed(1),
      beforePenalty: penalty1.toStringAsFixed(1),
      beforeResult: result1.toStringAsFixed(1),

      afterShare: (share2 * 100).toStringAsFixed(0),
      afterW3: w3.toStringAsFixed(1),
      afterW4: w4.toStringAsFixed(1),
      afterProfit: profit2.toStringAsFixed(1),
      afterPenalty: penalty2.toStringAsFixed(1),
      afterResult: result2.toStringAsFixed(1),

      effect: effect.toStringAsFixed(1),
    );
  }
}