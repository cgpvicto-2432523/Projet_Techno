import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String userId;

  BudgetService({required this.userId});

  DocumentReference<Map<String, dynamic>> get _budgetDoc =>
      _db.collection('users').doc(userId).collection('config').doc('budget');

  CollectionReference<Map<String, dynamic>> get _transactionsCol =>
      _db.collection('users').doc(userId).collection('transactions');

  Future<Map<String, dynamic>?> chargerBudget() async {
    final snap = await _budgetDoc.get();
    if (!snap.exists) return null;
    return snap.data();
  }

  Future<void> sauvegarderBudget({
    required double montantCible,
    required DateTime dateLimite,
    required String frequencePaie,
    required double epargneAccumulee,
  }) async {
    await _budgetDoc.set({
      'montantCible': montantCible,
      'dateLimite': Timestamp.fromDate(dateLimite),
      'frequencePaie': frequencePaie,
      'epargneAccumulee': epargneAccumulee,
    }, SetOptions(merge: true));
  }

  Future<List<Map<String, dynamic>>> chargerTransactions() async {
    final snap = await _transactionsCol.orderBy('date', descending: false).get();
    return snap.docs.map((doc) {
      final data = doc.data();
      final rawDate = data['date'];
      final DateTime parsedDate = rawDate is Timestamp
          ? rawDate.toDate()
          : (rawDate is DateTime ? rawDate : DateTime.now());

      return <String, dynamic>{
        'id': doc.id,
        'type': data['type'] ?? 'Dépense',
        'montant': ((data['montant'] ?? 0) as num).toDouble(),
        'categorie': data['categorie'] ?? 'Général',
        'note': data['note'] ?? '',
        'date': parsedDate,
      };
    }).toList();
  }

  Future<void> ajouterTransaction(Map<String, dynamic> tx) async {
    final rawDate = tx['date'];
    final Timestamp tsDate = rawDate is Timestamp
        ? rawDate
        : (rawDate is DateTime
            ? Timestamp.fromDate(rawDate)
            : Timestamp.now());

    await _transactionsCol.add({
      'type': tx['type'],
      'montant': ((tx['montant'] ?? 0) as num).toDouble(),
      'categorie': tx['categorie'] ?? 'Général',
      'note': tx['note'] ?? '',
      'date': tsDate,
    });
  }

  Future<void> reinitialiserDonnees() async {
    final batch = _db.batch();
    final txSnap = await _transactionsCol.get();
    for (final doc in txSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.set(
      _budgetDoc,
      {'epargneAccumulee': 0.0},
      SetOptions(merge: true),
    );
    await batch.commit();
  }
}