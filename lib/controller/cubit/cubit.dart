import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ne3ma/controller/cubit/state.dart';
import 'package:ne3ma/themes/themes.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());
  static HomeCubit get( BuildContext context) => BlocProvider.of(context);
    late Pal p;
   DateTime fDate = DateTime.now();
  var firebase=FirebaseFirestore;
 String sShift = 'صباحية';
  final shift = TextEditingController(), expenses = TextEditingController();
  final cash = TextEditingController(), wallet = TextEditingController();
  final note = TextEditingController(), cAmt = TextEditingController(), cReason = TextEditingController(),dept = TextEditingController();
    final cSupplier = TextEditingController();
  bool wFromWallet = false;

  String period = 'all', kind = 'all';

Future<void>createWithdrawal()async{
    emit(HomeCreateWithdrawalLoadingState());
    await FirebaseFirestore.instance.collection('records').add({
'type':'withdrawal',
'fromWallet':wFromWallet,
'amount':cAmt.text,
'reason':cReason.text,
"date":fDate,
'createdAt':FieldValue.serverTimestamp(),}).then((onValu){
      getAllRecords();
      emit(HomeCreateWithdrawalSuccessState());
      cAmt.clear();
      cReason.clear();
    }).catchError((onError){
      emit(HomeCreateWithdrawalFailState());
    });

}
Future<void>createDept()async{
    emit(HomeCreateDeptLoadingState());
    await FirebaseFirestore.instance.collection('records').add({
'type':'dept',
'supplier':cSupplier.text,
'amount':dept.text,
'createdAt':FieldValue.serverTimestamp(),
"date":fDate,
    }).then((onValu){
      getAllRecords();
      emit(HomeCreateDeptSuccessState());
      cSupplier.clear();
      dept.clear();
      openForm = null;
      msg = '';
    }).catchError((onError){
      emit(HomeCreateDeptFailState());
    });
}
Future<void> debtPayment()async{
    emit(HomeCreateDeptLoadingState());
    await FirebaseFirestore.instance.collection('records').add({
'type':'deptPayment','supplier':cSupplier.text,

'amount':dept.text,'createdAt':FieldValue.serverTimestamp(),

    }).then((onValu){
      getAllRecords();
      emit(HomeCreateDeptSuccessState());
      cSupplier.clear();
      dept.clear();
      openForm = null;
      msg = '';
    }).catchError((onError){
      emit(HomeCreateDeptFailState());
    });

}
Future<void> createshift(
  )async{
    emit(HomeCreatShiftLoadingState());
    await FirebaseFirestore.instance.collection('records').add({
'type':'shift',
'shift':sShift,
'createdAt':FieldValue.serverTimestamp(),
'cash':cash.text,
'expenses':expenses.text,
'wallet':wallet.text,
'note':note.text,
'date':fDate,
    }).then((onValu){
      getAllRecords();
      emit(HomeCreatShiftSuccessState());
      cash.clear();
      expenses.clear();
      wallet.clear();
      note.clear();
    }).catchError((onError){
      emit(HomeCreatShiftFailState());
    });
  }
  List<Map<String, dynamic>> allRecords = [];
  
double allCash=0;
double allExpenses=0;
double allWithdrawel=0;
double allWithdrawlelWallet=0;
double allWallet=0;
Future<void> getAllRecords() async {
  allCash=0;
  allExpenses=0;
  allWithdrawel=0;
  allWithdrawlelWallet=0;
  allWallet=0;
  emit(HomeGetAllRecordsLoadingState());

  try {
    // Get all documents from Firestore
    final snapshot = await FirebaseFirestore.instance
        .collection('records')
        .get();
allRecords = snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
_recalc();
emit(HomeGetAllRecordsSuccessState());
    // Convert documents to List<Map>
//     allRecords = snapshot.docs.map((doc) {
//       return {
//         ...doc.data(),
//         'id': doc.id,
//       };
//     }).toList();
// for (var record in allRecords) {
      
//         allCash += double.tryParse(record['cash'].toString()) ?? 0;
//         allWallet += double.tryParse(record['wallet'].toString()) ?? 0;
//         allExpenses += double.tryParse(record['expenses'].toString()) ?? 0;
//         if (record['type'] == 'withdrawal'&&record['fromWallet']==false) {
//           allWithdrawel += double.tryParse(record['amount'].toString()) ?? 0;
//         }
//         if (record['type'] == 'withdrawal'&&record['fromWallet']==true) {
//           allWithdrawlelWallet += double.tryParse(record['amount'].toString()) ?? 0;
//         }
//     }
//     // Emit success state
//     emit(HomeGetAllRecordsSuccessState());

    // Print results

  } catch (error) {
    emit(HomeGetAllRecordsFailState());
  }
}
Future<void> deleteRecord(String id) async {
  emit(HomeDeleteRecordLoadingState());
  try {
    await FirebaseFirestore.instance.collection('records').doc(id).delete();
    allRecords.removeWhere((r) => r['id'] == id);
    _recalc();
    emit(HomeDeleteRecordSuccessState());
  } catch (_) {
    emit(HomeDeleteRecordFailState());
  }
}
 String? openForm; 
  String msg = '';
    void toggle(String f) {
   
        openForm = openForm == f ? null : f;
        msg = '';
        emit(HomeOpenFormState());
      
  }

void handleChanged(dynamic x, Function on) {
  on(x);
  emit(HomeDropState());
}
String role = 'none';
bool get isManager => role == 'manager';

Future<void> login(String email, String pass) async {
  final cred = await FirebaseAuth.instance
      .signInWithEmailAndPassword(email: email, password: pass);
  await loadRole(cred.user!.uid);
}

Future<void> loadRole(String uid) async {
  final doc = await FirebaseFirestore.instance.collection('Users').doc(uid).get();
  role = (doc.data()?['role'] ?? 'none') as String;
  emit(HomeRoleLoadedState());
}

Future<void> logout() => FirebaseAuth.instance.signOut();
void changePeriod(String value) {
  period = value;
  _recalc();
  emit(HomeChangePeriodState());
}

void changeKind(String value) {
  kind = value;
  _recalc();
  emit(HomeChangeKindState());
}

DateTime? _toDate(dynamic v) {
  if (v is Timestamp) return v.toDate();
  if (v is DateTime) return v;
  return null;
}

double _n(dynamic v) => double.tryParse('${v ?? ''}') ?? 0;

DateTime? get _from {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  switch (period) {
    case 'today':
      return today;
    case 'week':
      return today.subtract(const Duration(days: 6));
    case 'month':
      return today.subtract(const Duration(days: 29));
    default:
      return null; // all
  }
}

/// The list the screen should show (period + kind, newest first)
List<Map<String, dynamic>> get filteredRecords {
  final from = _from;
  final list = allRecords.where((r) {
    if (from != null) {
      final d = _toDate(r['date']);
      if (d == null || d.isBefore(from)) return false;
    }
    final isShift = r['type'] == 'shift';
    final fromWallet = r['fromWallet'] == true;
    switch (kind) {
      case 'shift':
        return isShift;
      case 'wc': // withdrawal from cash
        return !isShift && !fromWallet;
      case 'ww': // withdrawal from wallet
        return !isShift && fromWallet;
      default:
        return true;
    }
  }).toList();

  list.sort((a, b) => (_toDate(b['date']) ?? DateTime(0))
      .compareTo(_toDate(a['date']) ?? DateTime(0)));
  return list;
}

/// Recomputes the top cards from the FILTERED list
double allInflow = 0;

// same formula as your first version: cash - expenses - cash withdrawals + inflow - wallet withdrawals
double get net =>
    allCash +allWallet-allWithdrawel;

void _recalc() {
  allCash = 0;
  allExpenses = 0;
  allWithdrawel = 0;
  allWithdrawlelWallet = 0;
  allInflow = 0;

  // 1) walk through ALL records oldest to newest to get each shift's inflow and the current balance
  final sorted = [...allRecords]..sort((a, b ) =>
      (_toDate(a['date']) ?? DateTime(0)).compareTo(_toDate(b['date']) ?? DateTime(0)));
  final inflowById = <String, double>{};
  double? prev;
  double since = 0;
  for (final r in sorted) {
    if (r['type'] == 'shift') {
      final w = _n(r['wallet']);
      inflowById[r['id']] = prev == null ? 0 : w - prev + since;
      prev = w;
      since = 0;
    } else if (r['fromWallet'] == true) {
      since += _n(r['amount']);
    }
  }
  allWallet = prev == null ? 0 : prev - since; // current balance (not affected by filters)

  // 2) totals for the FILTERED list only
  for (final r in filteredRecords) {
    if (r['type'] == 'shift') {
      allCash += _n(r['cash']);
      allExpenses += _n(r['expenses']);
      allInflow += inflowById[r['id']] ?? 0;
    } else if (r['fromWallet'] == true) {
      allWithdrawlelWallet += _n(r['amount']);
    } else {
      allWithdrawel += _n(r['amount']);
    }
  }
}
void changeDate(DateTime d) {
  fDate = d;
  emit(HomeDropState());
}
Future<void> updateEmail(String email) async {
  
  final user = FirebaseAuth.instance.currentUser;
    if(user==null){
      emit(HomeUpdateEmailFailState());
      return;
    }
    await user.verifyBeforeUpdateEmail(email).then((_) {
      print('Email update verification sent to $email');
      emit(HomeUpdateEmailSuccessState());
    }).catchError((error) {
      emit(HomeUpdateEmailFailState());
    });
  }
}