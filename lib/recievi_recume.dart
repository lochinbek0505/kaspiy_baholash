import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kaspiy_baholash/models/resume_data.dart';

class RecieveResume extends StatefulWidget {
  const RecieveResume({super.key});

  @override
  State<RecieveResume> createState() => _RecieveResumeState();
}

class _RecieveResumeState extends State<RecieveResume> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  List<resume_data> aa = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    setState(() => _isLoading = true);
    List<resume_data> tempList = [];

    try {
      final event = await db.collection("resume").get();

      for (var doc in event.docs) {
        final token = doc.data()['token'];
        if (token != null) {
          final docRef = await db.collection("check").doc(token).get();

          if (docRef.exists) {
            final data = docRef.data() as Map<String, dynamic>;
            if (data['pos'].toString() != "true") {
              tempList.add(resume_data(
                name: doc.data()['name'] ?? 'Noma\'lum',
                age: doc.data()['age'] ?? '-',
                specialty: doc.data()['specialty'] ?? '-',
                edu_level: doc.data()['edu_level'] ?? '-',
                place: doc.data()['place'] ?? '-',
                where_sdudeit: doc.data()['where_sdudeit'] ?? '-',
                language: doc.data()['language'] ?? '-',
                uid: token,
                data: doc.data()['data'] ?? '',
              ));
            }
          }
        }
      }
    } catch (e) {
      _showToast("Ma'lumotlarni yuklashda xatolik: $e", isError: true);
    } finally {
      if (mounted) {
        setState(() {
          aa = tempList;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> rejectCandidate(resume_data data) async {
    // Ekranda darhol o'zgarish ko'rinishi uchun
    setState(() => aa.remove(data));

    try {
      await db.collection('resume').doc(data.uid).delete();
      _showToast("${data.name} rad etildi", isError: true);
    } catch (e) {
      _showToast("Rad etishda xatolik yuz berdi", isError: true);
      getData(); // Xato bo'lsa qayta yuklaymiz
    }
  }

  Future<void> approveCandidate(resume_data data) async {
    setState(() => aa.remove(data));

    try {
      await db.collection("check").doc(data.uid).update({"pos": true});
      _showToast("${data.name} imtihonga qo'yildi!");
    } catch (e) {
      _showToast("Ruxsat berishda xatolik yuz berdi", isError: true);
      getData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "NOMZODLAR REZYUMESI",
          style: TextStyle(fontFamily: 'Inika', fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : aa.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: aa.length,
        itemBuilder: (context, index) {
          return _buildResumeCard(aa[index]);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_ind_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "Hozircha yangi nomzodlar yo'q",
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildResumeCard(resume_data data) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black12,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sarlavha (Ism)
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blueAccent.withOpacity(0.1),
                  radius: 24,
                  child: const Icon(Icons.person, color: Colors.blueAccent, size: 28),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    data.name,
                    style: const TextStyle(fontFamily: 'Inika', fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(),
            ),

            // Ma'lumotlar
            _buildInfoRow(Icons.cake_outlined, "Yoshi:", "${data.age} yosh"),
            _buildInfoRow(Icons.location_on_outlined, "Tug'ilgan joyi:", data.place),
            _buildInfoRow(Icons.school_outlined, "Ilmiy darajasi:", data.edu_level),
            _buildInfoRow(Icons.language_outlined, "Biladigan tillari:", data.language),
            _buildInfoRow(Icons.work_outline, "Mutaxassisligi:", data.specialty),
            _buildInfoRow(Icons.account_balance_outlined, "O'qigan joyi:", data.where_sdudeit),
            _buildInfoRow(Icons.verified_user_outlined, "Lavozimi:", "Sinov muddatida", valueColor: Colors.orange.shade700),

            const SizedBox(height: 25),

            // Tugmalar qismi
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => rejectCandidate(data),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("RAD ETISH", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2, // Ruxsat berish tugmasiga ko'proq joy beramiz
                  child: ElevatedButton(
                    onPressed: () => approveCandidate(data),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    child: const Text(
                      "IMTIHONGA RUXSAT",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Chiroyli ro'yxat yasash uchun yordamchi vidjet
  Widget _buildInfoRow(IconData icon, String title, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                  fontFamily: 'Inika',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? Colors.black87
              ),
            ),
          ),
        ],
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