import 'package:flutter/material.dart';
import 'package:learn_word/pages/ana_sayfa/ana_sayfa_page.dart';
import 'package:learn_word/pages/ana_sayfa/view_provider/ana_sayfa_provider.dart';
import 'package:learn_word/pages/home_page/widget/tab_item_button.dart';
import 'package:learn_word/pages/profil_page/profil_page.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Widget> _pages = [
    ChangeNotifierProvider(
      create: (context) => AnaSayfaProvider(),
      child: AnaSayfa(),
    ),
    ProfilPage(),
  ];

  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(12),
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            TabItemButton(
              icon: Icons.home,
              label: "Ana Sayfa",
              index: 0,
              isSelected: _selectedIndex == 0,
              onTap: () => _onItemTapped(0),
            ),
            TabItemButton(
              icon: Icons.person,
              label: "Profil",
              index: 1,
              isSelected: _selectedIndex == 1,
              onTap: () => _onItemTapped(1),
            ),
          ],
        ),
      ),
    );
  }
}
