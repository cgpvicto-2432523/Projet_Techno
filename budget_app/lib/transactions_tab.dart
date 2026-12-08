import 'package:flutter/material.dart';

const _vert = Color(0xFF1B5E20);

class TransactionsTab extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;

  const TransactionsTab({super.key, required this.transactions});

  @override
  State<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<TransactionsTab> {
  static const _nomsMois = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
  ];
  static const _moisCourts = [
    'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
    'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
  ];
  // Libellé du bouton -> type de transaction (null = tout)
  static const _filtres = {
    'Toutes': null,
    'Dépenses': 'Dépense',
    'Revenus': 'Revenu',
  };

  String _filtre = 'Toutes';
  late DateTime _mois;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _mois = DateTime(now.year, now.month);
  }

  bool get _estMoisCourant {
    final now = DateTime.now();
    return _mois.year == now.year && _mois.month == now.month;
  }

  void _changerMois(int delta) =>
      setState(() => _mois = DateTime(_mois.year, _mois.month + delta));

  (IconData, Color) _style(String categorie, bool depense) {
    if (!depense) return (Icons.account_balance_wallet_rounded, _vert);
    return switch (categorie.toLowerCase()) {
      'alimentation' || 'épicerie' => (Icons.shopping_cart_outlined, Colors.teal),
      'transport' => (Icons.directions_bus_filled_rounded, Colors.indigo),
      'logement' => (Icons.home_rounded, Colors.red),
      'loisirs' || 'abonnement gym' => (Icons.fitness_center_rounded, Colors.purple),
      'santé' || 'pharmacie' => (Icons.medical_services_outlined, Colors.deepOrange),
      _ => (Icons.shopping_bag_outlined, Colors.orange),
    };
  }

  @override
  Widget build(BuildContext context) {
    final duMois = widget.transactions.where((tx) {
      final d = tx['date'] as DateTime;
      return d.year == _mois.year && d.month == _mois.month;
    }).toList();

    double total(bool depense) => duMois
        .where((tx) => (tx['type'] == 'Dépense') == depense)
        .fold(0.0, (s, tx) => s + (tx['montant'] as double));

    final typeFiltre = _filtres[_filtre];
    final affichees = duMois
        .where((tx) => typeFiltre == null || tx['type'] == typeFiltre)
        .toList()
        .reversed; // plus récentes en haut

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Historique',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.calendar_month_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  for (final titre in _filtres.keys) ...[
                    Expanded(child: _boutonFiltre(titre)),
                    if (titre != _filtres.keys.last) const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 20),

              _Carte(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () => _changerMois(-1),
                    ),
                    Text(
                      '${_nomsMois[_mois.month - 1]} ${_mois.year}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: _estMoisCourant ? null : () => _changerMois(1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _CarteTotal(
                      titre: 'Total dépenses',
                      montant: total(true),
                      icone: Icons.arrow_downward_rounded,
                      couleur: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CarteTotal(
                      titre: 'Total revenus',
                      montant: total(false),
                      icone: Icons.arrow_upward_rounded,
                      couleur: _vert,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text('Transactions',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              if (affichees.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text('Aucune transaction trouvée',
                        style: TextStyle(color: Colors.grey.shade500)),
                  ),
                )
              else
                for (final tx in affichees) _ligne(tx),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ligne(Map<String, dynamic> tx) {
    final depense = tx['type'] == 'Dépense';
    final montant = tx['montant'] as double;
    final categorie = tx['categorie'] as String;
    final note = tx['note'] as String;
    final date = tx['date'] as DateTime;
    final (icone, couleur) = _style(categorie, depense);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _Carte(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: couleur.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icone, color: couleur),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(depense ? categorie : 'Revenu',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 3),
                  Text(note.isNotEmpty ? note : categorie,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${depense ? '-' : '+'}${montant.toStringAsFixed(0)} \$',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: depense ? Colors.red : _vert,
                  ),
                ),
                const SizedBox(height: 3),
                Text('${date.day} ${_moisCourts[date.month - 1]} ${date.year}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _boutonFiltre(String titre) {
    final actif = _filtre == titre;
    return GestureDetector(
      onTap: () => setState(() => _filtre = titre),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: actif ? _vert : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          titre,
          style: TextStyle(
            color: actif ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

/// Boîte blanche arrondie avec ombre légère (utilisée partout).
class _Carte extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const _Carte({required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      );
}

class _CarteTotal extends StatelessWidget {
  final String titre;
  final double montant;
  final IconData icone;
  final Color couleur;

  const _CarteTotal({
    required this.titre,
    required this.montant,
    required this.icone,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) => _Carte(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: couleur.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icone, color: couleur, size: 14),
                ),
                const SizedBox(width: 8),
                Text(titre, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            Text('${montant.toStringAsFixed(0)} \$',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      );
}