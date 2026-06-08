import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:kaspiy_baholash/login_Page.dart';
import 'package:kaspiy_baholash/recievi_recume.dart';
import 'package:kaspiy_baholash/user_page.dart'; // SignInPage shuning ichida deb hisobladik
import 'package:kaspiy_baholash/user_resume.dart';

import 'firebase_options.dart';

void main() async {
  // Firebase ishga tushishi uchun buni qo'shish shart
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true, // Zamonaviy UI uchun Material 3
        fontFamily: 'Inika',
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50, // Ochiq va toza fon
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch, // Tugmalarni to'liq ekranga cho'zish
            children: [
              // Yuqori qismdagi ikonka (Logotip o'rnida)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.indigo.withOpacity(0.1),
                ),
                child: const Icon(
                  Icons.assessment_rounded,
                  size: 80,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 30),

              // Sarlavha
              const Text(
                "Kadrlarni tanlash jarayoni ularni baholashni amalga oshiruvchi avtomatlashtirilgan test tizmi",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),

              // Qisqacha izoh
              const Text(
                "Tizimga kirish uchun profilingiz turini tanlang",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  fontFamily: 'Roboto', // Sarlavhadan farqli o'qishli shrift
                ),
              ),
              const SizedBox(height: 50),

              // Xodim tugmasi
              _buildModernButton(
                context: context,
                title: "Xodim sifatida kirish",
                icon: Icons.person_outline_rounded,
                color: Colors.blueAccent,
                onTap: () {
                  Navigator.push(
                    context,
                    // Agar SignInPage boshqa nomda bo'lsa, o'zgartirib olasiz
                    MaterialPageRoute(builder: (context) => SignInPage()),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Admin tugmasi
              _buildModernButton(
                context: context,
                title: "Admin sifatida kirish",
                icon: Icons.admin_panel_settings_outlined,
                color: Colors.indigo,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Zamonaviy tugma yasovchi yordamchi vidjet
  Widget _buildModernButton({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white, size: 26),
      label: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), // Aylanma burchaklar
        ),
        elevation: 5, // Soya
        shadowColor: color.withOpacity(0.5),
      ),
    );
  }
}