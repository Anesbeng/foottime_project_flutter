import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:foottime/admin/adminadd.dart';
import 'package:foottime/admin/homeadmin.dart';
import 'package:foottime/admin/setting.dart';
import 'package:foottime/screens/home.dart';
import 'package:foottime/screens/profile.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

class CustomBottomNavBar extends StatelessWidget {
  final BuildContext context;
  final int? selectedIndex;

  const CustomBottomNavBar({
    super.key,
    required this.context,
    this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: const Offset(0, -5),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Color(0xFF2ABC56).withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, -2),
            spreadRadius: 0,
          ),
        ],
        // Glassmorphism effect
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.95),
                  Colors.white.withOpacity(0.90),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: GNav(
                rippleColor: Color(0xFF2ABC56).withOpacity(0.1),
                hoverColor: Color(0xFF2ABC56).withOpacity(0.05),
                haptic: true,
                iconSize: 24,
                gap: 10,
                backgroundColor: Colors.transparent,
                color: Colors.grey.shade600,
                activeColor: Colors.white,
                tabBackgroundGradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2ABC56), Color(0xFF20A048)],
                ),
                tabBorderRadius: 16,
                tabMargin: const EdgeInsets.symmetric(horizontal: 4),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOutCubic,
                selectedIndex: selectedIndex ?? 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                onTabChange: (index) => _navigateToPage(context, index),
                tabs: [
                  // Home with modern icon and micro-interaction
                  GButton(
                    icon: Icons.home_rounded,
                    text: 'Accueil',
                    iconSize: 24,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                    leading: _buildAnimatedIcon(
                      Icons.home_rounded,
                      selectedIndex == 0,
                    ),
                  ),
                  // Profile with modern icon
                  GButton(
                    icon: Icons.person_rounded,
                    text: 'Profil',
                    iconSize: 24,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                    leading: _buildAnimatedIcon(
                      Icons.person_rounded,
                      selectedIndex == 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Animated icon with scale and color transition
  Widget _buildAnimatedIcon(IconData icon, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      transform: Matrix4.identity()..scale(isSelected ? 1.1 : 1.0),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          icon,
          key: ValueKey(isSelected),
          size: 24,
          color: isSelected ? Colors.white : Colors.grey.shade600,
        ),
      ),
    );
  }

  void _navigateToPage(BuildContext context, int index) {
    // Éviter la navigation si on est déjà sur la même page
    if (selectedIndex == index) return;

    final routes = [Homepage(), Profile()];

    // Animation de transition personnalisée
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => routes[index],
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 0.1);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          var fadeAnimation = Tween<double>(
            begin: 0.0,
            end: 1.0,
          ).animate(CurvedAnimation(parent: animation, curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(opacity: fadeAnimation, child: child),
          );
        },
      ),
    );
  }
}

// Version alternative avec effet Neumorphism
class NeumorphicBottomNavBar extends StatelessWidget {
  final BuildContext context;
  final int? selectedIndex;

  const NeumorphicBottomNavBar({
    super.key,
    required this.context,
    this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          // Ombre externe sombre
          BoxShadow(
            color: Colors.grey.shade400,
            offset: const Offset(8, 8),
            blurRadius: 20,
            spreadRadius: 1,
          ),
          // Ombre externe claire (highlight)
          const BoxShadow(
            color: Colors.white,
            offset: Offset(-8, -8),
            blurRadius: 20,
            spreadRadius: 1,
          ),
          // Ombre interne pour plus de profondeur
          BoxShadow(
            color: Colors.grey.shade300,
            offset: const Offset(4, 4),
            blurRadius: 15,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: GNav(
          rippleColor: Color(0xFF2ABC56).withOpacity(0.1),
          hoverColor: Color(0xFF2ABC56).withOpacity(0.05),
          haptic: true,
          iconSize: 22,
          gap: 12,
          backgroundColor: Colors.transparent,
          color: Colors.grey.shade700,
          activeColor: Colors.white,
          tabBackgroundColor: Color(0xFF2ABC56),
          tabBorderRadius: 20,
          tabMargin: const EdgeInsets.symmetric(horizontal: 6),
          duration: const Duration(milliseconds: 500),
          curve: Curves.elasticOut,
          selectedIndex: selectedIndex ?? 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          onTabChange: (index) => _navigateToPage(context, index),
          tabs: [
            GButton(
              icon: Icons.home_filled,
              text: 'Accueil',
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            GButton(
              icon: Icons.account_circle,
              text: 'Profil',
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToPage(BuildContext context, int index) {
    if (selectedIndex == index) return;

    final routes = [Homepage(), Profile()];

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => routes[index],
        transitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.elasticOut),
            ),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
      ),
    );
  }
}

class CustomBottomNavBar2 extends StatelessWidget {
  final BuildContext context;
  final int? selectedIndex;

  const CustomBottomNavBar2({
    super.key,
    required this.context,
    this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: const Offset(0, -5),
          ),
          BoxShadow(
            color: const Color(0xFF2ABC56).withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, -2),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.95),
                  Colors.white.withOpacity(0.90),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: GNav(
                rippleColor: const Color(0xFF2ABC56).withOpacity(0.1),
                hoverColor: const Color(0xFF2ABC56).withOpacity(0.05),
                haptic: true,
                iconSize: 24,
                gap: 10,
                backgroundColor: Colors.transparent,
                color: Colors.grey.shade600,
                activeColor: Colors.white,
                tabBackgroundGradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2ABC56), Color(0xFF20A048)],
                ),
                tabBorderRadius: 16,
                tabMargin: const EdgeInsets.symmetric(horizontal: 4),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOutCubic,
                selectedIndex: selectedIndex ?? 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                onTabChange: (index) => _navigateToPage(context, index),
                tabs: [
                  GButton(
                    icon: Icons.home_rounded,
                    text: 'Accueil',
                    leading: _buildAnimatedIcon(
                      Icons.home_rounded,
                      selectedIndex == 0,
                    ),
                  ),
                  GButton(
                    icon: Icons.add,
                    text: 'Ajouter',
                    leading: _buildAnimatedIcon(Icons.add, selectedIndex == 1),
                  ),
                  GButton(
                    icon: Icons.settings,
                    text: 'Paramètres',
                    leading: _buildAnimatedIcon(
                      Icons.settings,
                      selectedIndex == 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon(IconData icon, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      transform: Matrix4.identity()..scale(isSelected ? 1.1 : 1.0),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          icon,
          key: ValueKey(isSelected),
          size: 24,
          color: isSelected ? Colors.white : Colors.grey.shade600,
        ),
      ),
    );
  }

  void _navigateToPage(BuildContext context, int index) {
    final routes = [Homeadmin(), Adminadd(), AdminSettings()];

    // 👉 même si on est déjà sur la page, on fait pushReplacement pour forcer un refresh
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => routes[index],
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 0.1);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          var fadeAnimation = Tween<double>(
            begin: 0.0,
            end: 1.0,
          ).animate(CurvedAnimation(parent: animation, curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(opacity: fadeAnimation, child: child),
          );
        },
      ),
    );
  }
}

class NeumorphicBottomNavBar2 extends StatelessWidget {
  final BuildContext context;
  final int? selectedIndex;

  const NeumorphicBottomNavBar2({
    super.key,
    required this.context,
    this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade400,
            offset: const Offset(8, 8),
            blurRadius: 20,
            spreadRadius: 1,
          ),
          const BoxShadow(
            color: Colors.white,
            offset: Offset(-8, -8),
            blurRadius: 20,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.grey.shade300,
            offset: const Offset(4, 4),
            blurRadius: 15,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: GNav(
          rippleColor: const Color(0xFF2ABC56).withOpacity(0.1),
          hoverColor: const Color(0xFF2ABC56).withOpacity(0.05),
          haptic: true,
          iconSize: 22,
          gap: 12,
          backgroundColor: Colors.transparent,
          color: Colors.grey.shade700,
          activeColor: Colors.white,
          tabBackgroundColor: const Color(0xFF2ABC56),
          tabBorderRadius: 20,
          tabMargin: const EdgeInsets.symmetric(horizontal: 6),
          duration: const Duration(milliseconds: 500),
          curve: Curves.elasticOut,
          selectedIndex: selectedIndex ?? 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          onTabChange: (index) => _navigateToPage(context, index),
          tabs: [
            GButton(icon: Icons.home_filled, text: 'Accueil'),
            GButton(icon: Icons.add, text: 'Ajouter'),
            GButton(icon: Icons.settings, text: 'Paramètres'),
          ],
        ),
      ),
    );
  }

  void _navigateToPage(BuildContext context, int index) {
    if (selectedIndex == index) return;

    final routes = [Homeadmin(), Adminadd(), AdminSettings()];

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => routes[index],
        transitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.elasticOut),
            ),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
      ),
    );
  }
}
