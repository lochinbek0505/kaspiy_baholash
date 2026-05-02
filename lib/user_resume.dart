import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kaspiy_baholash/QuizPage.dart';
import 'package:kaspiy_baholash/models/employes_data.dart';
import 'package:kaspiy_baholash/models/resume_data.dart';

class ResumeForm extends StatefulWidget {
  final String uidd;

  const ResumeForm({super.key, required this.uidd});

  @override
  _ResumeFormState createState() => _ResumeFormState();
}

class _ResumeFormState extends State<ResumeForm> {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _specialtyController = TextEditingController();
  final TextEditingController _educationLevelController = TextEditingController();
  final TextEditingController _residenceController = TextEditingController();
  final TextEditingController _studyPlaceController = TextEditingController();
  final TextEditingController _languagesController = TextEditingController();

  String posis = "false";
  String send = "false";
  bool _isFetching = true;
  bool _isSubmitting = false;

  employes_data daaad = employes_data(
      add_time: "", procimity: 0, days: 0, name: "", degree: "");

  String _name = '';
  String _age = '';
  String _specialty = '';
  String _educationLevel = '';
  String _residence = '';
  String _studyPlace = '';
  String _languages = '';

  @override
  void initState() {
    super.initState();
    pos();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _specialtyController.dispose();
    _educationLevelController.dispose();
    _residenceController.dispose();
    _studyPlaceController.dispose();
    _languagesController.dispose();
    super.dispose();
  }

  Future<void> pos() async {
    try {
      final doc1 = await db.collection("check").doc(widget.uidd).get();
      if (doc1.exists) {
        final data = doc1.data() as Map<String, dynamic>;
        posis = data['pos'].toString();
        send = data['send'].toString();

        if (posis == 'true') {
          final docc = await db.collection("resume").doc(widget.uidd).get();
          if (docc.exists) {
            final dataa = docc.data() as Map<String, dynamic>;
            resume_data dd = resume_data(
              name: dataa['name'].toString(),
              age: dataa['age'].toString(),
              specialty: dataa['specialty'].toString(),
              edu_level: dataa['edu_level'].toString(),
              place: dataa['place'].toString(),
              where_sdudeit: dataa['where_sdudeit'].toString(),
              language: dataa['language'].toString(),
              uid: dataa['token'].toString(),
              data: dataa['data'].toString(),
            );
            daaad = employes_data(
              add_time: "",
              procimity: 0,
              days: 0,
              name: dd.name,
              degree: "Sinov muddati",
            );
          }
        }
      }
    } catch (e) {
      print("Error getting document: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isFetching = false;
        });
      }
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isSubmitting = true;
        _name = _nameController.text.trim();
        _age = _ageController.text.trim();
        _specialty = _specialtyController.text.trim();
        _educationLevel = _educationLevelController.text.trim();
        _residence = _residenceController.text.trim();
        _studyPlace = _studyPlaceController.text.trim();
        _languages = _languagesController.text.trim();
      });

      await addData(widget.uidd, _name, _age, _specialty, _educationLevel,
          _residence, _studyPlace, _languages);

      if (mounted) {
        setState(() {
          _isSubmitting = false;
          send = "true";
        });
        _showToast("Siz muvaffaqiyatli rezyume yubordingiz!");
      }
    } else {
      _showToast("Iltimos, barcha maydonlarni to'g'ri to'ldiring", isError: true);
    }
  }

  Future<void> addData(
      String uid,
      String name,
      String age,
      String specialty,
      String eduLevel,
      String place,
      String whereStudied,
      String language) async {
    DateTime now = DateTime.now();

    final user = <String, dynamic>{
      "name": name,
      "age": age,
      "specialty": specialty,
      "edu_level": eduLevel,
      "place": place,
      "where_sdudeit": whereStudied,
      "language": language,
      "token": uid,
      "data": now.millisecond.toString(),
    };

    final dat = <String, dynamic>{"pos": false, "send": true};

    try {
      await db.collection("check").doc(uid).set(dat);
      await db.collection("resume").doc(uid).set(user);
    } catch (error) {
      print('Failed to add document: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        title: const Text(
          "KASPIY BAHOLASH",
          style: TextStyle(fontFamily: 'Inika', fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!_isFetching)
            IconButton(
              icon: const Icon(Icons.quiz_outlined, size: 28),
              tooltip: "Test ishlash",
              onPressed: () {
                if (posis == "true") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => QuizPage(data: daaad)),
                  );
                } else {
                  _showToast('Hali rezyume tasdiqlanmagan', isError: true);
                }
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isFetching
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  "Rezyume to'ldirish",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Ma'lumotlaringizni to'liq va aniq kiriting",
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 25),

                _buildTextField(
                  controller: _nameController,
                  labelText: 'F.I.O',
                  icon: Icons.person_outline,
                  validator: (value) => value?.isEmpty ?? true ? 'F.I.O ni kiriting' : null,
                ),
                _buildTextField(
                  controller: _ageController,
                  labelText: 'Yoshi',
                  icon: Icons.calendar_today_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty ?? true ? 'Yoshingizni kiriting' : null,
                ),
                _buildTextField(
                  controller: _specialtyController,
                  labelText: 'Mutaxassisligi',
                  icon: Icons.work_outline,
                  validator: (value) => value?.isEmpty ?? true ? 'Mutaxassisligingizni kiriting' : null,
                ),
                _buildTextField(
                  controller: _educationLevelController,
                  labelText: 'Ilmiy darajangiz',
                  icon: Icons.school_outlined,
                  validator: (value) => value?.isEmpty ?? true ? 'Ilmiy darajangizni kiriting' : null,
                ),
                _buildTextField(
                  controller: _residenceController,
                  labelText: 'Yashash joyi',
                  icon: Icons.location_on_outlined,
                  validator: (value) => value?.isEmpty ?? true ? 'Yashash joyingizni kiriting' : null,
                ),
                _buildTextField(
                  controller: _studyPlaceController,
                  labelText: 'Tamomlagan OTMi',
                  icon: Icons.account_balance_outlined,
                  validator: (value) => value?.isEmpty ?? true ? 'Qaysi OTM ni tamomlagansiz' : null,
                ),
                _buildTextField(
                  controller: _languagesController,
                  labelText: "So'zlasha oladigan tillari",
                  icon: Icons.language_outlined,
                  validator: (value) => value?.isEmpty ?? true ? "Tillarni kiriting" : null,
                ),

                const SizedBox(height: 30),

                _isSubmitting
                    ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
                    : ElevatedButton(
                  onPressed: send == 'true'
                      ? () => _showToast('Siz avval rezyume yuborgansiz!', isError: true)
                      : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: send == 'true' ? Colors.grey : Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: send == 'true' ? 0 : 5,
                  ),
                  child: Text(
                    send == 'true' ? 'YUBORILGAN' : 'TASDIQLASH',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),

                const SizedBox(height: 30),

                if (send == 'true' || _name.isNotEmpty)
                  ResumeDisplay(
                    name: _name.isNotEmpty ? _name : 'Yuklanmoqda...',
                    age: _age,
                    specialty: _specialty,
                    educationLevel: _educationLevel,
                    residence: _residence,
                    studyPlace: _studyPlace,
                    languages: _languages,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    required String? Function(String?) validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        enabled: send != 'true', // Yuborilgan bo'lsa o'zgartirib bo'lmaydi
        decoration: InputDecoration(
          labelText: labelText,
          prefixIcon: Icon(icon, color: send == 'true' ? Colors.grey : Colors.blueAccent),
          filled: true,
          fillColor: send == 'true' ? Colors.grey.shade200 : Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.blueAccent, width: 2)),
          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.redAccent)),
        ),
      ),
    );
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

class ResumeDisplay extends StatelessWidget {
  final String name;
  final String age;
  final String specialty;
  final String educationLevel;
  final String residence;
  final String studyPlace;
  final String languages;

  const ResumeDisplay({
    super.key,
    required this.name,
    required this.age,
    required this.specialty,
    required this.educationLevel,
    required this.residence,
    required this.studyPlace,
    required this.languages,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Row(
              children: [
                Icon(Icons.assignment_ind_outlined, color: Colors.blueAccent),
                SizedBox(width: 10),
                Text(
                  "Kiritilgan Ma'lumotlar",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ],
            ),
            const Divider(height: 30, thickness: 1),
            _buildInfoRow('F.I.O', name),
            _buildInfoRow('Yoshi', age),
            _buildInfoRow('Mutaxassisligi', specialty),
            _buildInfoRow('Ilmiy darajasi', educationLevel),
            _buildInfoRow('Yashash joyi', residence),
            _buildInfoRow('Tamomlagan OTMi', studyPlace),
            _buildInfoRow("So'zlasha oladigan tillari", languages),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink(); // Bo'sh bo'lsa yashirish
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 15, color: Colors.black87),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}