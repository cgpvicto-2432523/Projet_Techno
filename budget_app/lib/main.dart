import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Budget Adaptatif',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20), 
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), 
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 24),
              _buildSavingsGauge(), 
              SizedBox(height: 24),
               _weeklyTargetCard(),
               SizedBox(height: 24),
               _buildQuickOverviewAndButton()
              
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(), 
    );
  }

  // Widget En-tête
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Bonjour Leah",
        style: TextStyle(fontSize:20,fontWeight: FontWeight.bold),),
        const SizedBox(width:8),
        IconButton( icon: const Icon(Icons.notifications_none_rounded),
        onPressed: (){},),
      ],
      );
   
  }
  Widget _buildSavingsGauge() {
  return Center(
    child: Column(
      children: [
        CircularPercentIndicator(
          radius: 90.0,      
          lineWidth: 12.0,     
          percent: 0.65,  
          animation: true,      
          circularStrokeCap: CircularStrokeCap.round,
          progressColor: const Color(0xFF1B5E20),  
          backgroundColor: Colors.grey.shade200,
          center: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text(
                "Objectif d'épargne",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              SizedBox(height: 4),
              Text(
                '650 \$',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              Text(
                'sur 1 000 \$',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF1B5E20).withOpacity(0.1), 
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            '65 % atteint',
            style: TextStyle(
              color: Color(0xFF1B5E20),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    ),
  );
}

  // Cible de la semaine

Widget _weeklyTargetCard(){
  return Container(
    padding: const EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      color: Color(0xFF1B5E20).withOpacity(0.1),
      borderRadius: BorderRadius.circular(16.0),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icône + Titre + Fleche
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1B5E20).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.track_changes_rounded, color: Color(0xFF1B5E20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Cible de la semaine',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Économiser 100 \$',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1B5E20)),
                  ),
                  Text(
                    'Il te reste 3 jours cette semaine !',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
        const SizedBox(height: 16),
        // Barre de progression horizontale
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: const LinearProgressIndicator(
            value: 0.6,
            minHeight: 8,
            backgroundColor: Color(0xFFE0E0E0),
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1B5E20)),
          ),
        ),
        const SizedBox(height: 8),
        //Texte du montant avancé
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            '60 \$ / 100 \$',
            style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}

Widget _buildQuickOverviewAndButton() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // En-tête de la section Aperçu rapide
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text(
            'Aperçu rapide',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            'Voir tout',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF1B5E20),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),

      // Les 2 cartes côte à côte (Dépenses & Épargne)
      Row(
        children: [
          // Carte 1 : Dépenses ce mois
          Expanded(
            child: _buildSummaryCard(
              icon: Icons.account_balance_wallet_outlined,
              iconColor: Colors.orange,
              iconBgColor: Colors.orange.shade50,
              label: 'Dépenses ce mois',
              amount: '742 \$',
              percentage: '↑ 12%',
              percentageColor: Colors.red,
              subtext: 'vs. mois dernier',
            ),
          ),
          const SizedBox(width: 12),
          // Carte 2 : Épargne ce mois
          Expanded(
            child: _buildSummaryCard(
              icon: Icons.savings_outlined,
              iconColor: const Color(0xFF1B5E20),
              iconBgColor: const Color(0xFF1B5E20).withOpacity(0.1),
              label: 'Épargne ce mois',
              amount: '320 \$',
              percentage: '↑ 18%',
              percentageColor: const Color(0xFF1B5E20),
              subtext: 'vs. mois dernier',
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),

      // Bouton vert "+ Ajouter une dépense"
      SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: () {
            // Ouvrira l'écran 2 "Saisie rapide" plus tard
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B5E20),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            elevation: 0,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text(
                '+ Ajouter une dépense',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'En 2 clics',
                style: TextStyle(fontSize: 10, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

// Widget réutilisable pour les cartes "Dépenses" et "Épargne"
Widget _buildSummaryCard({
  required IconData icon,
  required Color iconColor,
  required Color iconBgColor,
  required String label,
  required String amount,
  required String percentage,
  required Color percentageColor,
  required String subtext,
}) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.03),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              percentage,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: percentageColor,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                subtext,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

  // Widget Barre du bas 
  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index){
        setState(() {
          _currentIndex=index;
        });
      },
      selectedItemColor: const Color(0xFF1B5E20),
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
    items: const [
      BottomNavigationBarItem(
        icon: Icon(Icons.home_rounded),
        label: 'Accueil',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.bar_chart_rounded),
        label: 'Transactions',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.track_changes_rounded),
        label: 'Objectifs',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline_rounded),
        label: 'Profil',
      ),
    ],
    );
    
  }
}