import 'package:flutter/material.dart';

class AjouterTransactionPage extends StatefulWidget {
  const AjouterTransactionPage({super.key});

  @override
  State<AjouterTransactionPage> createState() => _AjouterTransactionPageState();
}

class _AjouterTransactionPageState extends State<AjouterTransactionPage> {
  bool _estExpense = true;
  String _categorieSelectionnee = 'Alimentation';
  DateTime _dateSelectionnee = DateTime.now();
  
  final TextEditingController _montantController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();


  final List _categories = [
    {'name': 'Alimentation', 'icon': Icons.restaurant},
    {'name': 'Transport', 'icon': Icons.directions_car},
    {'name': 'Logement', 'icon': Icons.home},
    {'name': 'Loisirs', 'icon': Icons.sports_esports},
    {'name': 'Santé', 'icon': Icons.medical_services},
    {'name': 'Éducation', 'icon': Icons.school},
    {'name': 'Vêtements', 'icon': Icons.checkroom},
    {'name': 'Autre', 'icon': Icons.more_horiz},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ajouter une transaction',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            
            // Sélecteur Dépense / Revenu
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _estExpense = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _estExpense ? const Color(0xFF1B5E20) : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '- Dépense',
                          style: TextStyle(
                            color: _estExpense ? Colors.white : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _estExpense = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_estExpense ? const Color(0xFF1B5E20) : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '+ Revenu',
                          style: TextStyle(
                            color: !_estExpense ? Colors.white : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Saisie du montant
            Center(
              child: SizedBox(
                width: 250,
                child: TextField(
                  controller: _montantController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: _estExpense ? Colors.black87 : const Color(0xFF1B5E20),
                  ),
                  decoration: const InputDecoration(
                    hintText: '\$ 0,00',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
            
            // Grille des catégories (Affichée uniquement pour les dépenses)
            if (_estExpense) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Catégorie',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Voir tout',
                      style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final String catName = cat['name'] as String;
                  final IconData catIcon = cat['icon'] as IconData;
                  final isSelected = _categorieSelectionnee == catName;
 
                  return GestureDetector(
                    onTap: () => setState(() => _categorieSelectionnee = catName),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF1B5E20).withOpacity(0.08) : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF1B5E20) : Colors.grey.shade200,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            catIcon,
                            color: isSelected ? const Color(0xFF1B5E20) : Colors.grey.shade700,
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            catName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? const Color(0xFF1B5E20) : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],

            // Section Date
            const Text(
              'Date',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                // Ouvre le calendrier natif Flutter
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _dateSelectionnee,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.light().copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: Color(0xFF1B5E20), // Couleur principale verte
                          onPrimary: Colors.white,
                          surface: Colors.white,
                          onSurface: Colors.black,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (picked != null && picked != _dateSelectionnee) {
                  setState(() {
                    _dateSelectionnee = picked;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                        const SizedBox(width: 12),
                        Text(
                          '${_dateSelectionnee.day}/${_dateSelectionnee.month}/${_dateSelectionnee.year}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Section Notes
            const Text(
              'Notes (optionnel)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: 'Ex. : courses, restaurant...',
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Bouton de validation
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: () {
                  final double? montant = double.tryParse(_montantController.text.replaceAll(',', '.'));
                  if(montant == null || montant<=0){
                    ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Veuillez entrer un montant valide'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                  }
                  final nouvelleTransaction = {
                  'type': _estExpense ? 'Dépense' : 'Revenu',
                  'montant': montant,
                  'categorie': _estExpense ? _categorieSelectionnee : 'Revenu',
                  'date': _dateSelectionnee,
                  'note': _noteController.text,
                  };
                  Navigator.pop(context, nouvelleTransaction);
                  
                },
                child: const Text(
                  'Ajouter',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}