import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kaspiy_baholash/main_page.dart'; // O'zingizdagi yo'lni tekshiring
import 'package:kaspiy_baholash/models/employes_data.dart';

class QuizPage extends StatefulWidget {
  final employes_data data;

  const QuizPage({super.key, required this.data});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  final List<Map<String, Object>> _questions = [
    {
      'questionText': 'Berilgan so‘zlar ichidan mantiqan ortiqchasini belgilang',
      'answers': ['A. Parij', 'B. London', 'C. Nyu-York', 'D. Tokio', 'E. Pekin'],
      'correctAnswer': 'C. Nyu-York',
    },
    {
      'questionText': '“Son” va “raqam” so‘z juftligi ma’nolaridan kelib chiqib, javoblar orasidan “so‘z” so‘zining juftini tanlang.',
      'answers': ['A. harf', 'B. jumla', 'C. hikoya', 'D. o‘qish', 'E. kitob'],
      'correctAnswer': 'A. harf',
    },
    {
      'questionText': 'Agar bugun shanba bo‘lsa, 29 kundan keyin haftaning qaysi kuni bo‘ladi?',
      'answers': ['A. juma', 'B. shanba', 'C. yakshanba', 'D. dushanba', 'E. seshanba'],
      'correctAnswer': 'B. shanba',
    },
    {
      'questionText': 'Agar hozir vaqt 09:46 bo‘lsa, 43 daqiqadan keyin soat necha bo‘ladi?',
      'answers': ['A. 10:19', 'B. 22:19', 'C. 10:29', 'D. 22:29', 'E. 09:03'],
      'correctAnswer': 'C. 10:29',
    },
    {
      'questionText': 'Ishchining maoshi dastlab 20% ga, so‘ngra yana 20% ga oshirilgan bo‘lsa, uning maoshi necha foizga oshgan?',
      'answers': ['A. 44', 'B. 50', 'C. 42', 'D. 40', 'E. 46'],
      'correctAnswer': 'A. 44',
    },
    {
      'questionText': 'Chakana savdo sotuvchisi ulgurji savdogardan olgan mahsulotini 20% lik ustama bilan sotdi. Agar jami tushum 240 ming bo‘lsa, u holda foyda qanchani tashkil qilgan.',
      'answers': ['A. 4,8 ming', 'B. 20 ming', 'C. 40 ming', 'D. 48 ming', 'E. 50 ming'],
      'correctAnswer': 'D. 48 ming',
    },
    {
      'questionText': 'Agar A harfi B harfidan 9 marta katta va B esa V dan 4 marta kichik bo‘lsa, u holda harflar orasidagi munosabatni toping',
      'answers': ['A. A>V', 'B. A<V', 'C. A=B', 'D. Aniqlab bo‘lmaydi'],
      'correctAnswer': 'A. A>V',
    },
    {
      'questionText': 'Buvasi nabirasining birinchi tug‘ilgan kuniga bitta kitob sovg‘a qildi. Ikkinchi tug‘ilgan kuniga – 3 ta, uchinchisiga – 9 ta, to‘rtinchisiga - 27 va hokazo. Nabirasi 5 yoshga to‘ldi. Unda qancha kitobi bo\'ldi?',
      'answers': ['A. 121', 'B. 100', 'C. 68', 'D. 98', 'E. 81'],
      'correctAnswer': 'E. 81',
    },
    {
      'questionText': 'Angliyaga amaliyot o‘tash uchun kelgan jami 22 talabaning 12 tasi ingliz tilida, 14 tasi nemis tilida gaplashadi. Qancha talaba ikkala tilda ham so‘zlashadi?',
      'answers': ['A. 11', 'B. 15', 'C. 5', 'D. 4', 'E. 7'],
      'correctAnswer': 'C. 5',
    },
    {
      'questionText': 'Oilaning 5 nafar a’zolari yoshlari yig‘indisi 78 ga teng. 4 yil avval 61 ga teng bo‘lgan. Oilaning eng kichik a’zosi necha yoshda?',
      'answers': ['A. 3', 'B. 4', 'C. 1', 'D. 2', 'E. 6'],
      'correctAnswer': 'A. 3',
    },
  ];

  int _currentQuestionIndex = 0;
  final Map<int, String> _answers = {};

  void _answerQuestion(String answer) {
    _answers[_currentQuestionIndex] = answer;

    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _showResult();
    }
  }

  void _showResult() {
    int correctAnswers = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_questions[i]['correctAnswer'] == _answers[i]) {
        correctAnswers++;
      }
    }

    double scorePercentage = (correctAnswers / _questions.length) * 100;
    bool isPassed = scorePercentage >= 60; // 60% dan o'tsa muvaffaqiyatli

    showDialog(
      context: context,
      barrierDismissible: false, // Ekranning chetiga bosib yopib yuborishni taqiqlash
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Icon(
              isPassed ? Icons.emoji_events_rounded : Icons.cancel_rounded,
              color: isPassed ? Colors.green : Colors.redAccent,
              size: 60,
            ),
            const SizedBox(height: 10),
            Text(
              isPassed ? "TABRIKLAYMIZ!" : "TESTDAN O'TA OLMDINGIZ",
              style: TextStyle(
                color: isPassed ? Colors.green : Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Text(
          "Siz ${_questions.length} ta savoldan $correctAnswers tasiga to'g'ri javob berdingiz.\n\nSizning natijangiz: ${scorePercentage.toStringAsFixed(0)}%",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isPassed ? Colors.green : Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(ctx); // Natija oynasini yopish
              if (isPassed) {
                _addToWorkersAndNavigate();
              } else {
                _navigateBackToHomePage();
              }
            },
            child: Text(
              isPassed ? "DAVOM ETISH" : "BOSH SAHIFAGA QAYTISH",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _addToWorkersAndNavigate() async {
    // Bazaga qo'shish
    final user = <String, dynamic>{
      "name": widget.data.name,
      "degree": widget.data.degree,
      "add_time": "",
      "days": 0,
      "procimity": 0
    };

    try {
      await db.collection("workers").doc(widget.data.name).set(user);
      _showSuccessDialog();
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Xatolik yuz berdi: $error'), backgroundColor: Colors.red),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 10),
            Text('Qabul qilindi', style: TextStyle(color: Colors.green)),
          ],
        ),
        content: const Text(
          "Siz sinov testidan yetarli ball oldingiz va xodimlarimiz safiga muvaffaqiyatli qo'shildingiz.",
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _navigateBackToHomePage();
            },
            child: const Text('TUSHUNARLI', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _navigateBackToHomePage() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
          (Route<dynamic> route) => false, // Barcha oldingi oynalarni yopib tashlaydi
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "SINOV TESTI",
          style: TextStyle(fontFamily: 'Inika', fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar (Jarayon ko'rsatkichi)
            LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / _questions.length,
              backgroundColor: Colors.grey.shade300,
              color: Colors.blueAccent,
              minHeight: 6,
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Savollar",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  Text(
                    "${_currentQuestionIndex + 1} / ${_questions.length}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                  ),
                ],
              ),
            ),

            // Savol va Javoblar qismi
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: QuizWidget(
                  questionData: _questions[_currentQuestionIndex],
                  answerQuestion: _answerQuestion,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuizWidget extends StatelessWidget {
  final Map<String, Object> questionData;
  final Function(String) answerQuestion;

  const QuizWidget({
    super.key,
    required this.questionData,
    required this.answerQuestion,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Savol matni
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            questionData['questionText'] as String,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 30),

        // Javob variantlari
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: (questionData['answers'] as List<String>).map((answer) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    backgroundColor: Colors.white,
                    side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.centerLeft, // Matnni chapga taqash
                  ),
                  onPressed: () => answerQuestion(answer),
                  child: Text(
                    answer,
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}