import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models/employes_data.dart';

class RatingPage extends StatefulWidget {
  const RatingPage({super.key});

  @override
  State<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends State<RatingPage> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  List<employes_data> aa = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkMonthAndGetData();
  }

  // Oyni tekshirish va ma'lumotlarni yuklashni boshqaruvchi asosiy funksiya
  Future<void> _checkMonthAndGetData() async {
    setState(() => _isLoading = true);

    DateTime now = DateTime.now();
    String formattedDate = DateFormat('MMMM').format(now);

    try {
      final doc = await db.collection("last_month").doc("oy").get();

      if (doc.exists && doc.data()?['oy'] == formattedDate) {
        // Agar joriy oy bo'lsa, shunchaki ma'lumotlarni yuklaymiz
        await getData();
      } else {
        // Yangi oy boshlangan bo'lsa, hammani reytingini nolga tushiramiz
        await updateAllDocuments(formattedDate);
      }
    } catch (e) {
      print("Oyni tekshirishda xatolik: $e");
      // Xatolik bo'lsa ham ekranda loading qotib qolmasligi uchun
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> updateAllDocuments(String currentMonth) async {
    WriteBatch batch = db.batch();

    try {
      QuerySnapshot querySnapshot = await db.collection("workers").get();

      for (QueryDocumentSnapshot document in querySnapshot.docs) {
        DocumentReference documentRef = db.collection("workers").doc(document.id);
        batch.update(documentRef, {
          "procimity": 0,
          "add_time": ""
        });
      }

      await batch.commit();

      // Oyni yangilash
      await db.collection("last_month").doc("oy").set({"oy": currentMonth});

      // Nolga tushirilgan ma'lumotlarni qayta yuklash
      await getData();
    } catch (e) {
      print("Barcha hujjatlarni yangilashda xatolik: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> getData() async {
    List<employes_data> tempList = [];

    try {
      final event = await db.collection("workers").get();

      for (var doc in event.docs) {
        final data = doc.data();
        // Faqat reytingi borlarni ro'yxatga qo'shamiz
        if (data['procimity'] != 0) {
          tempList.add(employes_data(
            name: data['name'] ?? 'Noma\'lum',
            degree: data['degree'] ?? '',
            add_time: data['add_time'] ?? '',
            procimity: (data['procimity'] as num).toDouble(),
            days: data['days'] ?? 0,
          ));
        }
      }

      // Reytingi bo'yicha kamayish tartibida (kattadan kichikka) sortlaymiz
      tempList.sort((a, b) => b.procimity.compareTo(a.procimity));

    } catch (e) {
      print("Ma'lumotlarni olishda xatolik: $e");
    } finally {
      if (mounted) {
        setState(() {
          aa = tempList;
          _isLoading = false;
        });
      }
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
          "ISHCHILAR REYTINGI",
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
          return _buildRatingCard(aa[index], index);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.emoji_events_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "Hozircha reyting shakllanmadi",
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            "Baholangan xodimlar shu yerda ko'rinadi",
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingCard(employes_data data, int index) {
    // Top 3 talik uchun maxsus ranglar
    Color rankColor;
    if (index == 0) {
      rankColor = Colors.amber.shade600; // Oltin
    } else if (index == 1) {
      rankColor = Colors.grey.shade500; // Kumush
    } else if (index == 2) {
      rankColor = Colors.brown.shade400; // Bronza
    } else {
      rankColor = Colors.blueAccent; // Qolganlar
    }

    return Card(
      elevation: 3,
      shadowColor: Colors.black12,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Yuqori qism: O'rni, Ismi va Bali
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    // O'rni (Reyting raqami)
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: rankColor.withOpacity(0.15),
                      child: Text(
                        "${index + 1}",
                        style: TextStyle(color: rankColor, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      data.name,
                      style: const TextStyle(fontFamily: 'Inika', fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                // To'plagan ball
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.show_chart_rounded, color: Colors.green, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        data.procimity.toStringAsFixed(2),
                        style: const TextStyle(color: Colors.green, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Divider(height: 1),
            ),
            // Pastki qism: Lavozimi va Oxirgi hisoblangan vaqti
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.work_outline_rounded, color: Colors.grey, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      data.degree,
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, color: Colors.grey, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      data.add_time.isNotEmpty ? data.add_time : "Kiritilmagan",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}