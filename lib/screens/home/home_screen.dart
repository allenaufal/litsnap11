import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:litsnap/screens/ai/tanya_ai_screen.dart';
import 'package:litsnap/screens/materi/materi_list_screen.dart';
import 'package:litsnap/screens/profile/profil_screen.dart';
import 'package:litsnap/screens/quiz/quiz_list_screen.dart';
import 'package:litsnap/screens/home/rekomendasi_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Text(
          "LitSnap",
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
            fontSize: 26,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: Color(0xFF7B61FF),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Selamat datang 👋",
              style: GoogleFonts.montserrat(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              "Siap belajar sesuatu yang baru hari ini?",
              style: GoogleFonts.montserrat(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _menuCard(context, Icons.book_rounded, "Materi", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MateriListScreen()),
                  );
                }),
                _menuCard(context, Icons.assignment_rounded, "Kuis", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const QuizListScreen()),
                  );
                }),
                _menuCard(context, Icons.auto_awesome, "Tanya AI", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TanyaAiScreen()),
                  );
                }),
              ],
            ),
            const SizedBox(height: 30),
            Text(
              "Rekomendasi untukmu",
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            const RekomendasiSection(),
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          selectedItemColor: const Color(0xFF7B61FF),
          unselectedItemColor: Colors.grey,
          elevation: 0,
          selectedLabelStyle: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
          onTap: (index) {
            if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MateriListScreen()),
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.book_rounded),
              label: "Materi",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: "Profil",
            ),
          ],
        ),
      ),
    );
  }

  Widget _hoverScale({required Widget child}) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool hovering = false;
        return MouseRegion(
          onEnter: (_) => setState(() => hovering = true),
          onExit: (_) => setState(() => hovering = false),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 1, end: hovering ? 1.05 : 1),
            duration: const Duration(milliseconds: 150),
            builder: (context, scale, child) {
              return Transform.scale(scale: scale, child: child);
            },
            child: child,
          ),
        );
      },
    );
  }

  Widget _menuCard(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return _hoverScale(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 80,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, size: 33, color: const Color(0xFF7B61FF)),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}