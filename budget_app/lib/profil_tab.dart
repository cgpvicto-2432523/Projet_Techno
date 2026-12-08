import 'package:flutter/material.dart';

class ProfilTab extends StatelessWidget {
  static const Color _vertFonce = Color(0xFF1B5E20);

  final String nomUtilisateur;
  final double montantCible;
  final DateTime dateLimite;
  final String frequencePaie;
  final double epargneActuelle;
  final int nombreTransactions;
  final VoidCallback? onModifierObjectif;
  final VoidCallback? onReinitialiserDonnees;

  const ProfilTab({
    super.key,
    this.nomUtilisateur = 'Leah',
    required this.montantCible,
    required this.dateLimite,
    required this.frequencePaie,
    required this.epargneActuelle,
    required this.nombreTransactions,
    this.onModifierObjectif,
    this.onReinitialiserDonnees,
  });

  String _formaterDateCourte(DateTime date) {
    final jour = date.day.toString().padLeft(2, '0');
    final mois = date.month.toString().padLeft(2, '0');
    return '$jour/$mois/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profil',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1D1F),
                ),
              ),
              const SizedBox(height: 20),

              // Carte identité utilisateur
              Container(
                padding: const EdgeInsets.all(16),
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
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: _vertFonce.withOpacity(0.12),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 30,
                        color: _vertFonce,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nomUtilisateur,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1D1F),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Budget Adaptatif • Mode prototype',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Résumé de l'objectif et des données en mémoire
              const Text(
                'Résumé du budget',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1D1F),
                ),
              ),
              const SizedBox(height: 10),
              Container(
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
                  children: [
                    _buildInfoRow(
                      icon: Icons.track_changes_rounded,
                      titre: 'Objectif d\'épargne',
                      valeur: '${montantCible.toStringAsFixed(0)} \$',
                    ),
                    const Divider(height: 1, indent: 52),
                    _buildInfoRow(
                      icon: Icons.savings_outlined,
                      titre: 'Épargne actuelle',
                      valeur: '${epargneActuelle.toStringAsFixed(0)} \$',
                    ),
                    const Divider(height: 1, indent: 52),
                    _buildInfoRow(
                      icon: Icons.calendar_today_outlined,
                      titre: 'Date limite',
                      valeur: _formaterDateCourte(dateLimite),
                    ),
                    const Divider(height: 1, indent: 52),
                    _buildInfoRow(
                      icon: Icons.repeat_rounded,
                      titre: 'Fréquence de paie',
                      valeur: frequencePaie,
                    ),
                    const Divider(height: 1, indent: 52),
                    _buildInfoRow(
                      icon: Icons.receipt_long_outlined,
                      titre: 'Transactions enregistrées',
                      valeur: '$nombreTransactions',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Actions rapides
              const Text(
                'Actions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1D1F),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: onModifierObjectif,
                  icon: const Icon(Icons.edit_outlined, size: 19),
                  label: const Text(
                    'Modifier l\'objectif d\'épargne',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _vertFonce,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: onReinitialiserDonnees,
                  icon: const Icon(Icons.restart_alt_rounded, size: 20),
                  label: const Text(
                    'Réinitialiser les données de test',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade200),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String titre,
    required String valeur,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: _vertFonce),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              titre,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1A1D1F),
              ),
            ),
          ),
          Text(
            valeur,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1D1F),
            ),
          ),
        ],
      ),
    );
  }
}