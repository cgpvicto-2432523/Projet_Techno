import 'package:flutter/material.dart';

class ObjectifsTab extends StatefulWidget {
  final double montantInitial;
  final DateTime? dateInitiale;
  final String frequenceInitiale;
  final ValueChanged? onSaveObjectif;
  final VoidCallback? onBack;

  const ObjectifsTab({
    super.key,
    this.montantInitial = 1000.0,
    this.dateInitiale,
    this.frequenceInitiale = 'Hebdomadaire',
    this.onSaveObjectif,
    this.onBack,
  });

  @override
  State<ObjectifsTab> createState() => _ObjectifsTabState();
}

class _ObjectifsTabState extends State<ObjectifsTab> {
  static const Color _vertFonce = Color(0xFF1F7A4C);
  static const Color _vertPastelCercle = Color(0xFFE3F2EA);
  static const Color _vertConseilBg = Color(0xFFEEF7F2);
  static const Color _bordureGrise = Color(0xFFE2E6EA);

  static const List<String> _moisFr = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];

  static const List<String> _frequences = [
    'Hebdomadaire',
    'Bihebdomadaire',
    'Mensuelle',
    'Autre',
  ];

  late final TextEditingController _montantController;
  late DateTime _dateLimite;
  late String _frequenceSelectionnee;

  @override
  void initState() {
    super.initState();
    _montantController = TextEditingController(
      text: widget.montantInitial.toStringAsFixed(0),
    );
    _dateLimite = widget.dateInitiale ?? DateTime(2026, 12, 31);
    _frequenceSelectionnee = widget.frequenceInitiale;
  }

  @override
  void dispose() {
    _montantController.dispose();
    super.dispose();
  }

  String _formaterDateFr(DateTime date) {
    return '${date.day} ${_moisFr[date.month - 1]} ${date.year}';
  }

  Future<void> _choisirDateLimite() async {
    final DateTime maintenant = DateTime.now();
    final DateTime premiereDate =
        maintenant.isBefore(_dateLimite) ? maintenant : _dateLimite;

    final DateTime? selection = await showDatePicker(
      context: context,
      initialDate: _dateLimite,
      firstDate: premiereDate,
      lastDate: DateTime(2035, 12, 31),
      locale: const Locale('fr', 'CA'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _vertFonce,
              onPrimary: Colors.white,
              onSurface: Color(0xFF1A1D1F),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selection != null) {
      setState(() {
        _dateLimite = selection;
      });
    }
  }

  double get _montantCible {
    final nettoye =
        _montantController.text.replaceAll(' ', '').replaceAll(',', '.');
    return double.tryParse(nettoye) ?? 0.0;
  }

  String _genererMessageConseil() {
    final double cible = _montantCible;
    if (cible <= 0) {
      return 'Entre un montant cible pour calculer le rythme d\'épargne recommandé selon ta fréquence de paie.';
    }

    final int joursRestants =
        _dateLimite.difference(DateTime.now()).inDays;

    if (joursRestants <= 0) {
      return 'Choisis une date limite future pour calculer le montant à mettre de côté à chaque paie.';
    }

    if (_frequenceSelectionnee == 'Autre') {
      return 'Avec un rythme personnalisé, répartis ${cible.toStringAsFixed(0)} \$ selon tes entrées d\'argent jusqu\'au ${_formaterDateFr(_dateLimite)}.';
    }

    double joursParPeriode;
    String uniteSingulier;
    String unitePluriel;
    String libellePeriode;

    switch (_frequenceSelectionnee) {
      case 'Bihebdomadaire':
        joursParPeriode = 14.0;
        uniteSingulier = 'paie aux deux semaines';
        unitePluriel = 'paies aux deux semaines';
        libellePeriode = 'aux deux semaines';
        break;
      case 'Mensuelle':
        joursParPeriode = 30.4375;
        uniteSingulier = 'mois';
        unitePluriel = 'mois';
        libellePeriode = 'par mois';
        break;
      case 'Hebdomadaire':
      default:
        joursParPeriode = 7.0;
        uniteSingulier = 'semaine';
        unitePluriel = 'semaines';
        libellePeriode = 'par semaine';
        break;
    }

    final int periodes =
        (joursRestants / joursParPeriode).ceil().clamp(1, 999);
    final int montantParPeriode = (cible / periodes).ceil();
    final String unite = periodes == 1 ? uniteSingulier : unitePluriel;

    return 'Avec une paie ${_frequenceSelectionnee.toLowerCase()}, il te faudra environ $periodes $unite pour atteindre ton objectif (à $montantParPeriode \$ $libellePeriode).';
  }

  void _enregistrer() {
    final double cible = _montantCible;
    if (cible <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer un montant cible valide.')),
      );
      return;
    }

    final objectifData = {
      'montantCible': cible,
      'dateLimite': _dateLimite,
      'frequencePaie': _frequenceSelectionnee,
    };

    widget.onSaveObjectif?.call(objectifData);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Objectif de ${cible.toStringAsFixed(0)} \$ enregistré ($_frequenceSelectionnee).',
        ),
        backgroundColor: _vertFonce,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Barre supérieure : < Nouvel objectif
              SizedBox(
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: widget.onBack ?? () {},
                        icon: const Icon(
                          Icons.chevron_left,
                          size: 28,
                          color: Color(0xFF1A1D1F),
                        ),
                      ),
                    ),
                    const Text(
                      'Nouvel objectif',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1D1F),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Icône cible + titre + sous-titre
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: _vertPastelCercle,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.track_changes,
                        size: 38,
                        color: _vertFonce,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Fixez votre objectif d\'épargne',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1D1F),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Un plan clair pour atteindre vos rêves.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6C757D),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Champ : Montant cible
              const Text(
                'Montant cible',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1D1F),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _bordureGrise),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.payments_outlined,
                      size: 20,
                      color: Color(0xFF1A1D1F),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _montantController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1A1D1F),
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    const Text(
                      '\$',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF6C757D),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Champ : Date limite
              const Text(
                'Date limite',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1D1F),
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _choisirDateLimite,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _bordureGrise),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 19,
                        color: Color(0xFF1A1D1F),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _formaterDateFr(_dateLimite),
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF1A1D1F),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: Color(0xFF6C757D),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Section : Fréquence de paie (grille 2x2)
              const Text(
                'Fréquence de paie',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1D1F),
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 12,
                childAspectRatio: 3.1,
                children: _frequences.map((freq) {
                  final bool estSelectionne = _frequenceSelectionnee == freq;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _frequenceSelectionnee = freq;
                      });
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: estSelectionne ? _vertFonce : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: estSelectionne ? _vertFonce : _bordureGrise,
                        ),
                      ),
                      child: Text(
                        freq,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: estSelectionne
                              ? Colors.white
                              : const Color(0xFF1A1D1F),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Encadré Conseil
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _vertConseilBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 18,
                          color: _vertFonce,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Conseil',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1D1F),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _genererMessageConseil(),
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: Color(0xFF495057),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Bouton Enregistrer
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _enregistrer,
                  icon: const Icon(Icons.check, size: 20),
                  label: const Text(
                    'Enregistrer',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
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
            ],
          ),
        ),
      ),
    );
  }
}