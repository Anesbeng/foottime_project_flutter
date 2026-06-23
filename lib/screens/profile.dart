import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:foottime/components/bottomnavig.dart';
import 'package:foottime/screens/editprofile.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  String _userName = 'Chargement...';
  String _userEmail = 'Chargement...';
  int? _userPhone;
  String numcard = 'Non renseigné';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      User? currentUser = _auth.currentUser;
      if (currentUser != null) {
        DocumentSnapshot userDoc =
            await _firestore.collection('users').doc(currentUser.uid).get();

        if (userDoc.exists) {
          Map<String, dynamic> userData =
              userDoc.data() as Map<String, dynamic>;

          setState(() {
            _userName =
                userData['name'] ?? currentUser.displayName ?? 'Utilisateur';
            _userEmail =
                userData['email'] ??
                currentUser.email ??
                'Email non disponible';

            if (userData['phone'] is int) {
              _userPhone = userData['phone'];
            } else if (userData['phone'] != null) {
              _userPhone = int.tryParse(userData['phone'].toString());
            }

            numcard = userData['cardId']?.toString() ?? 'Non renseigné';
          });
        } else {
          setState(() {
            _userName = currentUser.displayName ?? 'Utilisateur';
            _userEmail = currentUser.email ?? 'Email non disponible';
            _userPhone = null;
          });
        }
      }
    } catch (e) {
      setState(() {
        _userName = 'Erreur de chargement';
        _userEmail = 'Erreur de chargement';
        _userPhone = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Text(
            'Profile',
            style: TextStyle(
              color: Colors.black,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        context: context,
        selectedIndex: 1, // Index pour Profile
      ),
      body: Column(
        children: [
          SizedBox(height: 80),
          Center(
            child: CircleAvatar(
              radius: 70,
              foregroundImage: AssetImage('assets/images/profile.webp'),
            ),
          ),
          SizedBox(height: 10),

          Center(
            child: Text(
              _userName,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 10),

          Center(
            child: Text(
              _userEmail,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 10),

          Center(
            child: Text(
              "0${_userPhone.toString()}",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 60),

          TextButton(
            onPressed: () {
              User? currentUser = _auth.currentUser;
              if (currentUser != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => Editprofile(
                          id: currentUser.uid, // 👈 pass UID here
                          email: _userEmail,
                          name: _userName,
                          cardid: numcard,
                          numphone: _userPhone ?? 0,
                        ),
                  ),
                );
              }
            },

            style: ButtonStyle(
              fixedSize: MaterialStateProperty.all(Size(300, 30)),
              backgroundColor: MaterialStateProperty.all(Color(0xFF2ABC56)),
              foregroundColor: MaterialStateProperty.all(Colors.white),
              padding: MaterialStateProperty.all(
                EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            child: Text(
              'Edit profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          SizedBox(height: 10),

          TextButton(
            onPressed: _isLoading ? null : _showLogoutDialog,
            style: ButtonStyle(
              fixedSize: MaterialStateProperty.all(Size(300, 30)),
              backgroundColor: MaterialStateProperty.all(
                _isLoading ? Colors.grey : Colors.red,
              ),
              foregroundColor: MaterialStateProperty.all(Colors.white),
            ),
            child:
                _isLoading
                    ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                    : Text(
                      'Log out',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red),
              SizedBox(width: 8),
              Text('Déconnexion'),
            ],
          ),
          content: Text(
            'Êtes-vous sûr de vouloir vous déconnecter ?',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fermer la dialog
              },
              child: Text('Annuler', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fermer la dialog
                _handleLogout(); // Effectuer la déconnexion
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Se déconnecter'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleLogout() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Déconnexion de Firebase Auth
      await _auth.signOut();

      // Message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Déconnexion réussie'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: Duration(seconds: 2),
        ),
      );

      // Attendre un peu pour que l'utilisateur voie le message
      await Future.delayed(Duration(seconds: 1));

      // Navigation vers la page de connexion
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false, // Supprimer toutes les routes précédentes
      );
    } catch (e) {
      // Gestion des erreurs
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 8),
              Expanded(child: Text('Erreur lors de la déconnexion: $e')),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
