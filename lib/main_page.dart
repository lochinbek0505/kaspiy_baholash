import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

// O'zingizdagi yo'llarni tekshirib oling
import 'package:kaspiy_baholash/QuizPage.dart';
import 'package:kaspiy_baholash/recievi_recume.dart';
import 'package:kaspiy_baholash/reyting_page.dart';
import 'models/employes_data.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final TextEditingController _controller = TextEditingController();

  List<employes_data> aa = [];
  List<double> time = [-1, -1, -1, -1];
  String dropdownValue = 'Yaxshi';

  final List<String> items = ['Yomon', 'Qoniqarli', 'Yaxshi', "A'lo"];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    try {
      final event = await db.collection("workers").get();
      List<employes_data> loadedData = [];
      for (var doc in event.docs) {
        loadedData.add(employes_data(
          name: doc.data()['name'] ?? '',
          degree: doc.data()['degree'] ?? '',
          add_time: doc.data()['add_time'] ?? '',
          procimity: doc.data()['procimity'] ?? 0,
          days: doc.data()['days'] ?? 0,
        ));
      }
      setState(() {
        aa = loadedData;
        _isLoading = false;
      });
    } catch (e) {
      _showToast("Ma'lumotlarni yuklashda xatolik yuz berdi", isError: true);
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Kadrlarni tanlash jarayoni ularni baholashni amalga oshiruvchi avtomatlashtirilgan test tizmi",
          style: TextStyle(fontFamily: 'Inika', fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          // Reyting sahifasi tugmasi (Rasmni o'rniga ikonka)
          IconButton(
            icon: const Icon(Icons.analytics_outlined, size: 28),
            tooltip: 'Reyting',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const RatingPage()));
            },
          ),
          // Rezyumelar sahifasi
          IconButton(
            icon: const Icon(Icons.groups_outlined, size: 28),
            tooltip: 'Rezyumelar',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const RecieveResume()));
            },
          ),
          // Yangi xodim qo'shish (Rasmni o'rniga ikonka)
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 28),
            tooltip: "Xodim qo'shish",
            onPressed: _showAddDialog,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : aa.isEmpty
          ? const Center(child: Text("Hozircha xodimlar yo'q", style: TextStyle(fontSize: 16, color: Colors.grey)))
          : ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10),
        itemCount: aa.length,
        itemBuilder: (context, index) {
          return _buildEmployeeCard(aa[index], index);
        },
      ),
    );
  }

  Widget _buildEmployeeCard(employes_data data, int index) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showPerformanceDialog(data, index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.blueAccent.withOpacity(0.1),
                      child: const Icon(Icons.person, color: Colors.blueAccent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        data.name,
                        style: const TextStyle(fontFamily: 'Inika', fontSize: 16, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  // Rasm o'rniga ikonka
                  const Icon(Icons.work_outline_rounded, size: 18, color: Colors.green),
                  const SizedBox(width: 6),
                  Text(
                    data.degree,
                    style: const TextStyle(color: Colors.green, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDialog() {
    String name = "";
    String degree = "";

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          title: const Text("Yangi xodim qo'shish", textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  onChanged: (text) => name = text,
                  decoration: InputDecoration(
                    labelText: 'F.I.O',
                    hintText: 'Ism va sharif',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  onChanged: (text) => degree = text,
                  decoration: InputDecoration(
                    labelText: 'Lavozimi',
                    hintText: 'Xodim lavozimi',
                    prefixIcon: const Icon(Icons.work_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("BEKOR QILISH", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (name.trim().isNotEmpty && degree.trim().isNotEmpty) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizPage(
                        data: employes_data(name: name, degree: degree, add_time: "", days: 0, procimity: 0),
                      ),
                    ),
                  ).then((_) {
                    // Dialog yopiladi
                  });
                } else {
                  _showToast("Iltimos, barcha maydonlarni to'ldiring", isError: true);
                }
              },
              child: const Text("SAQLASH", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showPerformanceDialog(employes_data data, int index) {
    String rest = "";
    String respons = "";
    String localDropdownValue = dropdownValue;

    // Dialog ochilganda vaqtlarni tozalash
    time = [-1, -1, -1, -1];
    _controller.clear();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder( // Vaqt o'zgarganda faqat dialogni yangilash uchun
            builder: (context, setStateDialog) {
              return Dialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Samaradorlikni baholash",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),

                      // Ishga kelgan vaqti
                      _buildTimePickerButton(
                        title: time[0] == -1
                            ? 'Ishga kelgan vaqtni tanlang'
                            : 'Kelgan vaqti: ${time[0].toInt().toString().padLeft(2, '0')}:${time[1].toInt().toString().padLeft(2, '0')}',
                        icon: Icons.login_rounded,
                        onTap: () async {
                          await _selectTime(context, "E");
                          setStateDialog(() {}); // Dialogni yangilash
                        },
                      ),
                      const SizedBox(height: 12),

                      // Ishdan ketgan vaqti
                      _buildTimePickerButton(
                        title: time[2] == -1
                            ? 'Ishdan ketgan vaqtni tanlang'
                            : 'Ketgan vaqti: ${time[2].toInt().toString().padLeft(2, '0')}:${time[3].toInt().toString().padLeft(2, '0')}',
                        icon: Icons.logout_rounded,
                        onTap: () async {
                          await _selectTime(context, "K");
                          setStateDialog(() {});
                        },
                      ),
                      const SizedBox(height: 15),

                      TextField(
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                        onChanged: (text) => rest = text,
                        decoration: InputDecoration(
                          labelText: 'Ishdagi tanaffuslar (minut)',
                          prefixIcon: const Icon(Icons.coffee_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 15),

                      TextField(
                        keyboardType: TextInputType.number,
                        controller: _controller,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                        onChanged: (text) {
                          if (text.isNotEmpty && int.parse(text) > 100) {
                            _controller.text = "100";
                            respons = "100";
                          } else {
                            respons = text;
                          }
                        },
                        decoration: InputDecoration(
                          labelText: 'Vazifa bajarilishi (%)',
                          prefixIcon: const Icon(Icons.task_alt_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 15),

                      DropdownButtonFormField<String>(
                        value: localDropdownValue,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        items: items.map((String value) {
                          return DropdownMenuItem<String>(value: value, child: Text(value));
                        }).toList(),
                        onChanged: (newValue) {
                          setStateDialog(() => localDropdownValue = newValue!);
                        },
                      ),
                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            if (time[0] != -1 && time[2] != -1 && rest.isNotEmpty && respons.isNotEmpty) {
                              double respon = 0;
                              switch (localDropdownValue) {
                                case 'Yomon': respon = -2; break;
                                case 'Qoniqarli': respon = 0; break;
                                case 'Yaxshi': respon = 2; break;
                                case "A'lo": respon = 4; break;
                              }

                              _updateEmployeeScore(
                                  _calculateScore(time[0], time[1], time[2], time[3], double.parse(rest), double.parse(respons), respon),
                                  data, index);
                              Navigator.pop(context);
                            } else {
                              _showToast("Iltimos, barcha maydonlarni to'ldiring", isError: true);
                            }
                          },
                          child: const Text("SAQLASH", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(color: Colors.redAccent),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            _deleteUser(data.name);
                            Navigator.pop(context);
                            setState(() => aa.remove(data));
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text("Xodimni o'chirish"),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
        );
      },
    );
  }

  Widget _buildTimePickerButton({required String title, required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blueAccent),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontSize: 15, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, String times) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      if (times == "E") {
        time[0] = pickedTime.hour.toDouble();
        time[1] = pickedTime.minute.toDouble();
      } else {
        time[2] = pickedTime.hour.toDouble();
        time[3] = pickedTime.minute.toDouble();
      }
    }
  }

  double _calculateScore(double startH, double startM, double endH, double endM, double restTime, double useful, double responsibility) {
    double penalty = 0;
    if (startH - 9 >= 0) {
      penalty = startM > 0 ? ((startH - 9) * 60 + startM) * 0.01 : ((startH - 9) * 60) * 0.01;
    }

    double workTime = endH < startH
        ? ((endH - startH - 1) * 60 + 60 + endM - startM) * 0.01
        : ((endH - startH) * 60 + endM - startM) * 0.01;

    double restPenalty = 0;
    if (restTime > 120) {
      restPenalty = (restTime - 120) * 0.01;
    } else if (restTime == 120) {
      restPenalty = -1;
    } else {
      restPenalty = -(120 - restTime) * 0.01;
    }

    double use = useful * 0.1;
    return workTime - penalty - restPenalty + use + responsibility;
  }

  void _updateEmployeeScore(double newScore, employes_data data, int index) {
    String formattedDate = DateFormat('MM-dd-yyyy').format(DateTime.now());

    if (formattedDate != data.add_time) {
      db.collection("workers").doc(data.name).update({
        "procimity": FieldValue.increment(newScore),
        "days": FieldValue.increment(1),
        "add_time": formattedDate
      }).catchError((e) => print("Error updating document $e"));

      setState(() {
        aa[index] = employes_data(
          add_time: formattedDate,
          procimity: data.procimity + newScore, // Lokal state'ni ham yangilaymiz
          days: data.days + 1,
          name: data.name,
          degree: data.degree,
        );
      });
      _showToast("Samaradorlik hisoblandi!");
    } else {
      _showToast("Bugun bu ishchi samaradorligi hisoblangan", isError: true);
    }
  }

  Future<void> _deleteUser(String userId) async {
    try {
      await db.collection('workers').doc(userId).delete();
      _showToast("Xodim muvaffaqiyatli o'chirildi");
    } catch (e) {
      _showToast("Xodimni o'chirishda xatolik yuz berdi", isError: true);
    }
  }

  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
          ],
        ),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}