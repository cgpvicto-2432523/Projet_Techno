import 'package:budget_app/objectifs_tab.dart';
import 'package:budget_app/profil_tab.dart';
import 'package:budget_app/services/budget_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'add_transaction_screen.dart';
import 'firebase_options.dart';
import 'historique_transactions_page.dart';
import 'transactions_tab.dart';

Future<void> main() async {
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

  final BudgetService _budgetService = BudgetService(userId: 'leah_demo');
  final List<Map<String, dynamic>> _transactions = [];

  double _montantCible = 1000.0;
  DateTime _dateLimite = DateTime(2026, 12, 31);
  String _frequencePaie = 'Hebdomadaire';
  double _epargneAccumulee = 0.0;

  @override
  void initState() {
    super.initState();
    _chargerDonneesFirebase();
  }

  Future<void> _chargerDonneesFirebase() async {
    try {
      final budgetData = await _budgetService.chargerBudget();
      final txList = await _budgetService.chargerTransactions();

      if (!mounted) return;
      setState(() {
        if (budgetData != null) {
          _montantCible =
              ((budgetData['montantCible'] ?? 1000.0) as num).toDouble();
          final rawDate = budgetData['dateLimite'];
          if (rawDate is Timestamp) {
            _dateLimite = rawDate.toDate();
          }
          _frequencePaie =
              (budgetData['frequencePaie'] ?? 'Hebdomadaire') as String;
          _epargneAccumulee =
              ((budgetData['epargneAccumulee'] ?? 0.0) as num).toDouble();
        }

        _transactions
          ..clear()
          ..addAll(txList);
      });
    } catch (e) {
      debugPrint('Erreur chargement Firestore : $e');
    }
  }

  Future<void> _sauvegarderEtatBudget() async {
    try {
      await _budgetService.sauvegarderBudget(
        montantCible: _montantCible,
        dateLimite: _dateLimite,
        frequencePaie: _frequencePaie,
        epargneAccumulee: _epargneAccumulee,
      );
    } catch (e) {
      debugPrint('Erreur sauvegarde budget Firestore : $e');
    }
  }

  double get _totalDepenses {
    double total = 0;
    for (var tx in _transactions) {
      if (tx['type'] == 'Dépense') {
        total += ((tx['montant'] ?? 0) as num).toDouble();
      }
    }
    return total;
  }

  double get _totalRevenus {
    double total = 0;
    for (var tx in _transactions) {
      if (tx['type'] == 'Revenu') {
        total += ((tx['montant'] ?? 0) as num).toDouble();
      }
    }
    return total;
  }

  double get _epargneNette {
    final fluxNet = _totalRevenus - _totalDepenses;
    final total = _epargneAccumulee + (fluxNet > 0 ? fluxNet : 0.0);
    return total > 0 ? total : 0.0;
  }

  Future<void> _reinitialiserDonnees() async {
    setState(() {
      _transactions.clear();
      _epargneAccumulee = 0.0;
    });

    try {
      await _budgetService.reinitialiserDonnees();
    } catch (e) {
      debugPrint('Erreur réinitialisation Firestore : $e');
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Données réinitialisées.'),
        backgroundColor: Color(0xFF1B5E20),
      ),
    );
  }

  Future<void> _ouvrirPageAjout() async {
    final nouvelleTransaction = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AjouterTransactionPage(),
      ),
    );

    if (nouvelleTransaction != null) {
      setState(() {
        _transactions.add(nouvelleTransaction);
      });

      try {
        await _budgetService
            .ajouterTransaction(Map<String, dynamic>.from(nouvelleTransaction));
      } catch (e) {
        debugPrint('Erreur ajout transaction Firestore : $e');
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaction ajoutée avec succès !'),
          backgroundColor: Color(0xFF1B5E20),
        ),
      );
    }
  }

  Future<void> _ajouterEpargneSemaine() async {
    final controller = TextEditingController();

    final double? ajout = await showDialog<double>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ajouter à l\'épargne cette semaine'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Montant économisé cette semaine',
              suffixText: '\$',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onSubmitted: (value) {
              final propre = value.replaceAll(' ', '').replaceAll(',', '.');
              final parsed = double.tryParse(propre);
              if (parsed != null && parsed >= 0) {
                Navigator.of(dialogContext).pop(parsed);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                FocusScope.of(dialogContext).unfocus();
                final propre = controller.text
                    .replaceAll(' ', '')
                    .replaceAll(',', '.');
                final parsed = double.tryParse(propre);
                if (parsed != null && parsed >= 0) {
                  Navigator.of(dialogContext).pop(parsed);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
              ),
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });

    if (ajout != null && mounted) {
      setState(() {
        _epargneAccumulee += ajout;
      });
      await _sauvegarderEtatBudget();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Montant ajouté à votre épargne !'),
          backgroundColor: Color(0xFF1B5E20),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildHomeContent(),
      TransactionsTab(transactions: _transactions),
      ObjectifsTab(
        montantInitial: _montantCible,
        dateInitiale: _dateLimite,
        frequenceInitiale: _frequencePaie,
        onBack: () {
          setState(() {
            _currentIndex = 0;
          });
        },
        onSaveObjectif: (data) async {
          setState(() {
            _montantCible = data['montantCible'] as double;
            _dateLimite = data['dateLimite'] as DateTime;
            _frequencePaie = data['frequencePaie'] as String;
            _currentIndex = 0;
          });
          await _sauvegarderEtatBudget();
        },
      ),
      ProfilTab(
        nomUtilisateur: 'Leah',
        montantCible: _montantCible,
        dateLimite: _dateLimite,
        frequencePaie: _frequencePaie,
        epargneActuelle: _epargneNette,
        nombreTransactions: _transactions.length,
        onModifierObjectif: () {
          setState(() {
            _currentIndex = 2;
          });
        },
        onReinitialiserDonnees: _reinitialiserDonnees,
      ),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildSavingsGauge(),
            const SizedBox(height: 24),
            _weeklyTargetCard(),
            const SizedBox(height: 24),
            _buildQuickOverviewAndButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Bonjour Leah",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildSavingsGauge() {
    final double ratio = _montantCible > 0
        ? (_epargneNette / _montantCible).clamp(0.0, 1.0)
        : 0.0;
    final int pourcentage = (ratio * 100).round();

    return Center(
      child: Column(
        children: [
          CircularPercentIndicator(
            radius: 90.0,
            lineWidth: 12.0,
            percent: ratio,
            animation: true,
            animateFromLastPercent: true,
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: const Color(0xFF1B5E20),
            backgroundColor: Colors.grey.shade200,
            center: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Objectif d'épargne",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_epargneNette.toStringAsFixed(0)} \$',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'sur ${_montantCible.toStringAsFixed(0)} \$',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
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
            child: Text(
              '$pourcentage % atteint',
              style: const TextStyle(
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

  Widget _weeklyTargetCard() {
    final double resteTotal =
        (_montantCible - _epargneNette).clamp(0.0, double.infinity);
    final int joursRestants = _dateLimite.difference(DateTime.now()).inDays;
    final bool dateDepassee = joursRestants <= 0;

    final int semainesRestantes =
        dateDepassee ? 1 : (joursRestants / 7.0).ceil().clamp(1, 999);

    final double aEconomiserCetteSemaine = resteTotal <= 0
        ? 0.0
        : (dateDepassee ? resteTotal : (resteTotal / semainesRestantes));

    final double ratioSemaine = resteTotal <= 0
        ? 1.0
        : aEconomiserCetteSemaine > 0
            ? (_epargneNette / (_epargneNette + aEconomiserCetteSemaine))
                .clamp(0.0, 1.0)
            : 1.0;

    final String sousTitreTemps = resteTotal <= 0
        ? 'Objectif final atteint !'
        : dateDepassee
            ? 'Date limite dépassée — reste ${resteTotal.toStringAsFixed(0)} \$'
            : 'Reste ${resteTotal.toStringAsFixed(0)} \$ sur $semainesRestantes ${semainesRestantes == 1 ? 'semaine' : 'semaines'}';

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = 2;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: const Color(0xFF1B5E20).withOpacity(0.1),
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B5E20).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.track_changes_rounded,
                    color: Color(0xFF1B5E20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cible de la semaine',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        resteTotal <= 0
                            ? '0 \$ à économiser'
                            : 'Économiser ${aEconomiserCetteSemaine.ceil()} \$ cette semaine',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                      Text(
                        sousTitreTemps,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _ajouterEpargneSemaine,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ajouter Epargne'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF1B5E20),
                    backgroundColor: Colors.white.withOpacity(0.75),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratioSemaine,
                minHeight: 8,
                backgroundColor: const Color(0xFFE0E0E0),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF1B5E20),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Toucher la carte pour ajuster l\'objectif',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  resteTotal <= 0
                      ? '${_montantCible.toStringAsFixed(0)} \$ / ${_montantCible.toStringAsFixed(0)} \$'
                      : 'Reste ${resteTotal.toStringAsFixed(0)} \$ à couvrir',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickOverviewAndButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Aperçu rapide',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        HistoriqueTransactionsPage(transactions: _transactions),
                  ),
                );
              },
              child: const Text(
                'Voir tout',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF1B5E20),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.account_balance_wallet_outlined,
                iconColor: Colors.orange,
                iconBgColor: Colors.orange.shade50,
                label: 'Dépenses ce mois',
                amount: '${_totalDepenses.toStringAsFixed(2)} \$',
                percentage: '↑ 12%',
                percentageColor: Colors.red,
                subtext: 'vs. mois dernier',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.savings_outlined,
                iconColor: const Color(0xFF1B5E20),
                iconBgColor: const Color(0xFF1B5E20).withOpacity(0.1),
                label: 'Épargne ce mois',
                amount: '${_totalRevenus.toStringAsFixed(2)} \$',
                percentage: '↑ 18%',
                percentageColor: const Color(0xFF1B5E20),
                subtext: 'vs. mois dernier',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _ouvrirPageAjout,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              elevation: 0,
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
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

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        setState(() {
          _currentIndex = index;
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