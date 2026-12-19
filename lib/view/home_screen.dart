

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ne3ma/controller/cubit/cubit.dart';
import 'package:ne3ma/controller/cubit/state.dart';
import 'package:ne3ma/themes/themes.dart';
import 'package:ne3ma/view/logout.dart';
import 'package:ne3ma/view/setting.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HomePage extends StatelessWidget {

  HomePage({super.key});

  late Pal p;

  
  String _two(int n) => n.toString().padLeft(2, '0');
  String _d(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
  // أرقام عربي + فاصل آلاف زي الـ HTML بالظبط (٤,٢٠٠ ج)


  @override
  Widget build(BuildContext context) {
    p = MediaQuery.of(context).platformBrightness == Brightness.dark ? Pal.dark : Pal.light;
  
    return BlocProvider(
      create: (context) => HomeCubit()..getAllRecords()..loadRole(FirebaseAuth.instance.currentUser!.uid),

      child: BlocConsumer<HomeCubit, HomeState>(
        listener: (context, state) {
          
          // Handle state changes if needed
        },
        builder: (context, state) {
          HomeCubit cubit = HomeCubit.get(context);
          final items = cubit.filteredRecords;  
          return Scaffold(
            backgroundColor: p.bg,
            body: SafeArea(
              child: Skeletonizer(
                enabled: state is HomeGetAllRecordsLoadingState ,
                child: Center(
                  child:
                     ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: ListView(
                            padding: const EdgeInsets.all(14),
                            children: [
                              Top(p: p, cubit: cubit),
                    //  _top(),
                    NetBox( bgColor: p, net: cubit.net),
                      // _netBox(net),
                       const SizedBox(height: 8),
                     // _pair(_box('إجمالي النقدية', _m(cash), p.gr), _box('المصاريف', _m(exp), p.rd)),
                      Pair( a: Box(t:'إجمالي النقدية' , v: _m(cubit.allCash-cubit.allWithdrawel), bg: p.card, brColor: p.br,txtColor: p.mu,moneyColor: p.gr,),b: Box(t: 'المصاريف', v: _m(cubit.allExpenses), bg: p.card, brColor: p.br,txtColor: p.mu,moneyColor: p.rd,),),
                      
                
                       Pair( a: Box(t: 'سحب من النقدية', v: _m(cubit.allWithdrawel), bg: p.card, brColor: p.br,txtColor: p.mu,moneyColor: p.rd,),b: Box(t: 'سحب من فودافون', v: _m(cubit.allWithdrawlelWallet), bg: p.card, brColor: p.br,txtColor: p.mu,moneyColor: p.rd,),),
                      
                      // _pair(_box('وارد فودافون من الزباين', _m(inn), p.gr),
                         //  _box('📱 رصيد فودافون الحالي', prev == null ? '—' : _m(prev - since), p.tx)),
                           Pair( a: Box(t:'وارد فودافون من الزباين', v: _m(cubit.allInflow), bg: p.card, brColor: p.br,txtColor: p.mu,moneyColor: p.gr,),b: Box(t: '📱 رصيد فودافون الحالي', v: _m(cubit.allWallet), bg: p.card, brColor: p.br,txtColor: p.mu,moneyColor: p.tx,),),
                      
                       const SizedBox(height: 4),
                       if (cubit.isManager) ...[
                        Column(
                          spacing: 10 ,
                          children: [
                            Row(children: [
                              Expanded(child: _btn('✅ تقفيل وردية', p.ac, Colors.white, () {
                              //  cubit.createshift();
                                cubit.toggle('s');
                              })),
                              const SizedBox(width: 8),
                              Expanded(child: _btn('💸 تسجيل سحب', p.tx, p.bg, () => cubit.toggle('w'))),
                            ]),
                            Row(children: [
                              Expanded(child: _btn('🧾 مديونية جديدة', p.card, p.tx, () {
                              //  cubit.createshift();
                                cubit.toggle('d');
                              })),
                              const SizedBox(width: 8),
                              Expanded(child: _btn('💵 تسديد مديونية', p.card, p.tx, () => cubit.toggle('P'))),
                            ]),
                          ],
                        ),
                        if (cubit.openForm == 's') _shiftForm( cubit: cubit,context: context),
                        if (cubit.openForm == 'w') _wdForm(cubit: cubit,context: context),
                        if (cubit.openForm == 'd') _debtForm(cubit: cubit,context: context),
                        if (cubit.openForm == 'P') _paymentForm(cubit: cubit,context: context),
                      ],
                      SizedBox(height: 8),
                      _chips({'today': 'اليوم', 'week': '٧ أيام', 'month': '٣٠ يوم', 'all': 'الكل'}, cubit.period,
                          (k) {
                            cubit.changePeriod(k);
                          //   setState(() {
                          //   period = k;
                          // });
                          }),
                      _chips({'all': 'الكل', 'shift': 'ورديات', 'wc': 'سحب نقدية', 'ww': 'سحب فودافون'}, cubit.kind,
                          (k) {
                            cubit.changeKind(k);
                          //   setState(() {
                          //   kind = k;
                          //   print("Kind changed to: $k");
                          // });
                          }),
                      // if (list.isEmpty) _note('لا توجد حركات'),
                      // for (final r in list) r.isShift ? _shiftRow(r, inflow[r.id]) : _wdRow(r),
                     
                      items.isEmpty?
                              _note('لا توجد حركات'):
                            
                      ListView.builder
                      (itemCount: items.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final r = items[index];
                          return ShiftRow(

                            record: r, bg: p.card, brColor: p.br, txtColor: p.tx,onDelete: (){
                            cubit.deleteRecord(r['id']);

                          },isManager: cubit.isManager,);
                        }),
                      _note(cubit.msg.isNotEmpty ? cubit.msg : (cubit.isManager ? 'وضع المدير: تعديل كامل' : 'وضع المشاهدة: عرض فقط')),
                    ],
                  ),
                ),
                            ),
              ),
          ),
        );
  }),
    );
  }

  // ---------- مكونات بنفس شكل الـ HTML ----------

 

  Widget _chips(Map<String, String> items, String cur, void Function(String) on) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final e in items.entries)
              GestureDetector(
                onTap: () {
                  on(e.key);
                  
                },
                child: Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: cur == e.key ? p.tx : p.card,
                    border: Border.all(color: p.br),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(e.value, style: TextStyle(fontSize: 13, color: cur == e.key ? p.bg : p.tx)),
                ),
              ),
          ]),
        ),
      );


  


  Widget _btn(String t, Color bg, Color fg, VoidCallback f) => GestureDetector(
        onTap: f,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: Text(t, style: TextStyle(color: fg, fontSize: 15)),
        ),
      );

  Widget _note(String t) => Padding(
      padding: const EdgeInsets.all(8), child: Center(child: Text(t, style: TextStyle(color: p.mu, fontSize: 12))));

  // ---------- النماذج (inline زي الـ HTML) ----------
  Widget _formBox(String title, List<Widget> kids) => Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(10),
        decoration: dec(bgColor: p.card, brColor: p.br),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: TextStyle(color: p.tx, fontWeight: FontWeight.bold)),
          ...kids.map((k) => Padding(padding: const EdgeInsets.only(top: 6), child: k)),
        ]),
      );

  Widget _lbl(String t) => Text(t, style: TextStyle(fontSize: 12, color: p.mu));

  Widget _field(TextEditingController c, String hint, {bool num = true}) => TextField(
        controller: c,
        keyboardType: num ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        style: TextStyle(color: p.tx, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: p.mu),
          filled: true,
          fillColor: p.bg,
          isDense: true,
          contentPadding: const EdgeInsets.all(10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: p.br)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: p.br)),
        ),
      );

  Widget _drop<T>(T v, Map<T, String> items, void Function(T) on, HomeCubit cubit) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: p.bg, border: Border.all(color: p.br), borderRadius: BorderRadius.circular(8)),
        child: DropdownButton<T>(
          value: v,
          isExpanded: true,
          underline: const SizedBox(),
          dropdownColor: p.card,
          style: TextStyle(color: p.tx, fontSize: 15),
          items: [for (final e in items.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
          onChanged: (x) {
            
             cubit.handleChanged(x, on);
         
          },
        ),
      );

  Widget _dateField({required BuildContext context, required HomeCubit cubit}) => GestureDetector(
        onTap: () async {
          final d = await showDatePicker(
            firstDate: DateTime(2020),
            context: context,
            initialDate: cubit.fDate,
            lastDate: DateTime.now()
          );
          if (d != null) {
           
             cubit.fDate = d;
          }
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: p.bg, border: Border.all(color: p.br), borderRadius: BorderRadius.circular(8)),
          child: Text(_d(cubit.fDate), style: TextStyle(color: p.tx, fontSize: 15)),
        ),
      );



  Widget _shiftForm(
    {
      required HomeCubit cubit,
      required BuildContext context,
    }
  ) => _formBox('تقفيل وردية', [
        _lbl('التاريخ'), _dateField(context: context, cubit: cubit),
        _lbl('الوردية'),
        _drop<String>(cubit.sShift, {'صباحية': 'صباحية','مسائية': 'مسائية',}, (v) => cubit.sShift = v, cubit),
        _lbl('النقدية آخر الوردية'), _field(cubit.cash, '0'),
        _lbl('مصاريف'), _field(cubit.expenses, '0'),
        // _lbl('مصاريف أخرى'), _field(cOther, '0'),
        _lbl('رصيد فودافون كاش الآن'), _field(cubit.wallet, '0'),
        _field(cubit.note, 'ملاحظة (اختياري)', num: false),
        _btn('حفظ التقفيل', p.ac, Colors.white, () {
        
          cubit.createshift();
          
          // if (_v(cCash) == 0 && _v(cWallet) == 0) return;
          // setState(() {
          //   _all.add(Rec.shift(_nextId++, DateTime(fDate.year, fDate.month, fDate.day), sShift, _v(cCash),
          //       _v(cLabor), _v(cOther), _v(cWallet), cNote.text));
          //   for (final c in [cCash, cLabor, cOther, cWallet, cNote]) {
          //     c.clear();
          //   }
            cubit.openForm = null;
          // });
        }),
      ]);

  Widget _wdForm({required HomeCubit cubit, required BuildContext context}) => _formBox('تسجيل سحب', [
        _lbl('التاريخ'), _dateField(context: context, cubit: cubit),
        _lbl('اتسحب من'),
        _drop<bool>(cubit.wFromWallet, {false: 'النقدية', true: 'محفظة فودافون كاش'}, (v) => cubit.wFromWallet = v, cubit),
        _lbl('المبلغ'), _field(cubit.cAmt, '0'),
        _lbl('اتسحب ليه؟'), _field(cubit.cReason, 'مثال: سحب شريك، شراء خامات...', num: false),
        _btn('حفظ السحب', p.ac, Colors.white, () {

          // if (_v(cubit.cAmt) <= 0 || cubit.cReason.text.trim().isEmpty) {
          //   setState(() => msg = 'اكتب المبلغ وسبب السحب');
          //   return;
          // }
          
          cubit.createWithdrawal();
          //   cubit.cAmt.clear();
          //   cubit.cReason.clear();
            cubit.openForm = null;
            cubit.msg = '';
         
        }),
      ]);
 Widget _debtForm({required HomeCubit cubit, required BuildContext context}) => _formBox('مديونية جديدة (بضاعة أخدتها ولسه ما دفعتش)', [
        _lbl('التاريخ'), _dateField(context: context, cubit: cubit),
        _lbl('اسم التاجر / الجهة'),
        _field(cubit.cSupplier, 'مثال: تاجر الخضار', num: false),
        // _supChips(false),
        _lbl('المبلغ'), _field(cubit.dept, '0'),
        _field(cubit.note, 'ملاحظة (اختياري)', num: false),
        if (cubit.msg.isNotEmpty) Text(cubit.msg, style: TextStyle(color: p.rd, fontSize: 13)),
        _btn('حفظ المديونية', p.ac, Colors.white, () {
          cubit.createDept();
        }),
      ]);

  Widget _paymentForm({required HomeCubit cubit, required BuildContext context}) => _formBox('تسديد مديونية (بيتخصم من مديونية التاجر)', [
        _lbl('التاريخ'), _dateField(context: context, cubit: cubit),
        _lbl('التاجر'),
        _field(cubit.cSupplier, 'اختار من تحت أو اكتب الاسم', num: false),
        // _supChips(true),
        _lbl('اتدفع من'),
        _drop<bool>(cubit.wFromWallet, {false: 'النقدية', true: 'محفظة فودافون كاش'}, (v) => cubit.wFromWallet = v, cubit),
        _lbl('المبلغ'), _field(cubit.cAmt, '0'),
        _field(cubit.note, 'ملاحظة (اختياري)', num: false),
        if (cubit.msg.isNotEmpty) Text(cubit.msg, style: TextStyle(color: p.rd, fontSize: 13)),
        _btn('حفظ التسديد', p.ac, Colors.white, () {
          
          // final name = cubit.cSupplier.text.trim();
          // final bal = _debts[name] ?? 0;
          // if (name.isEmpty || _v(cubit.cAmt) <= 0) {
          //   setState(() => msg = 'اختار التاجر واكتب المبلغ');
          //   return;
          // }
          // if (bal <= 0.5) {
          //   setState(() => msg = 'مفيش مديونية على "$name"');
          //   return;
          // }
          // if (_v(cAmt) > bal + 0.5) {
          //   setState(() => msg = 'المبلغ أكبر من المتبقي (${_m(bal)})');
          //   return;
          // }
          // _col.add({
          //   'type': 'debt_payment',
          //   'date': _ts,
          //   'createdAt': FieldValue.serverTimestamp(),
          //   'supplier': name,
          //   'amount': _v(cAmt),
          //   'source': wFromWallet ? 'wallet' : 'cash',
          //   'note': cNote.text.trim(),
          // });
          // _done();
        }),
      ]);

}

class Box extends StatelessWidget {
final  String t, v;
  final Color bg,brColor, txtColor,moneyColor;

  const new({
    super.key,
    required this.t,
    required this.v,
    required this.bg,
    required this.brColor,
    required this.txtColor,
    required this.moneyColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(

        padding: const EdgeInsets.all(10),
        decoration: dec(bgColor: bg, brColor: brColor),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: TextStyle(fontSize: 12, color: txtColor)),
          const SizedBox(height: 2),
          Text(v, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: moneyColor)),
        ]),
      
    );
  }
}

class Pair extends StatelessWidget {
  final Widget a, b;
  const new({
    super.key,
    required this.a,
    required this.b,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [Expanded(child: a), const SizedBox(width: 8), Expanded(child: b)]),
      
      
    );
  }
}

class NetBox extends StatelessWidget {
  final Pal bgColor;
  final double net;
  const new({
    super.key,
    required this.bgColor,
    required this.net,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: dec(bgColor: bgColor.ac, brColor: bgColor.br) ,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('الصافي = نقدية + وارد فودافون',
              style: TextStyle(fontSize: 12, color: Color(0xFFFFFFEE))),
          const SizedBox(height: 2),
          Text(_m(net), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        ]),
    );
  }

  
}
BoxDecoration dec({required Color bgColor, required Color brColor}) {
  
    return BoxDecoration(
    color:  bgColor, borderRadius: BorderRadius.circular(12), border:  Border.all(color: brColor));
  }

class Top extends StatelessWidget {
  const new({
    super.key,
    required this.p,
    required this.cubit,
  });

  final Pal p;
  final HomeCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row( children: [
              Text('🍽️ حسابات المطعم', style: TextStyle(color: p.tx, fontSize: 20, fontWeight: FontWeight.bold)),Spacer(),
              LogoutButton(p: p,),
              SettingsButton(p: p)
          
              ]),
          );
  }
}


class Rec {
  final int id;
  final DateTime date;
  final bool isShift;
  final String shift, note, reason;
  final double cash, labor, other, wallet, amount;
  final bool fromWallet;
  Rec.shift(this.id, this.date, this.shift, this.cash, this.labor, this.other, this.wallet, [this.note = ''])
      : isShift = true, fromWallet = false, amount = 0, reason = '';
  Rec.withdraw(this.id, this.date, this.fromWallet, this.amount, this.reason)
      : isShift = false, shift = '', cash = 0, labor = 0, other = 0, wallet = 0, note = '';
}
  String _m(double v) {
    final n = v.round().abs().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
    final ar = n.replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
    return '${v.round() < 0 ? '-' : ''}$ar ج';
  }
class ShiftRow extends StatelessWidget {
  final Map<String, dynamic> record;
  final VoidCallback? onDelete;
  final bool isManager; 

  final Color bg, brColor, txtColor, subColor, positive, negative;

  const ShiftRow({
    super.key,
    required this.record,
    required this.isManager,
    this.onDelete,
    this.bg = Colors.white,
    this.brColor = const Color(0xFFE9E3D8),
    this.txtColor = const Color(0xFF1A1A1A),
    this.subColor = const Color(0xFF8A8580),
    this.positive = const Color(0xFF2E7D4F),
    this.negative = const Color(0xFFC0392B),
  });

  num _num(dynamic v) => v is num ? v : (num.tryParse('${v ?? ''}') ?? 0);

  // 2200 -> ٢,٢٠٠
  String _fmt(num n) {
    final s = n.abs().round().toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
    const ar = '٠١٢٣٤٥٦٧٨٩';
    return s.split('').map((c) {
      final i = int.tryParse(c);
      return i == null ? c : ar[i];
    }).join();
  }

  String _money(num n) => '${_fmt(n)} ج';

  String _date(dynamic v) {
    DateTime? d;
    if (v is DateTime) {
      d = v;
    } else if (v is int) {
      d = DateTime.fromMillisecondsSinceEpoch(v);
    } else {
      try {
        d = (v as dynamic).toDate();
      } catch (_) {}
    }
    if (d == null) return '';
    String two(int x) => x.toString().padLeft(2, '0');
    return '${two(d.day)}-${two(d.month)}-${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final type = (record['type'] ?? 'shift').toString();
    final date = _date(record['date']);
    final note = (record['note'] ?? '').toString().trim();
  String ?sign ;
    String title;
    num amount;
    bool isIncome;
    final lines = <String>[];

    if (type == 'shift') {
  final cash = _num(record['cash']);
  final wallet = _num(record['wallet']);
  final expenses = _num(record['expenses']);

  title = 'وردية ${record['shift'] ?? ''}'.trim();
  amount = cash;      // full cash, expenses are not subtracted
  isIncome = true;    // always green
sign = '';
  // cash is no longer in the bottom lines
  if (expenses > 0) lines.add('مصروفات ${_money(expenses)}');
  if (wallet > 0) lines.add('رصيد فودافون ${_money(wallet)}');
  if (note.isNotEmpty) lines.add(note);
}else if (type == 'dept') {
  sign = '+';
  title = 'مديونية جديدة';
  amount = -_num(record['amount']);
  isIncome = false;
  final supplier = (record['supplier'] ?? '').toString().trim();
  if (supplier.isNotEmpty) lines.add('التاجر: $supplier');
  if (note.isNotEmpty) lines.add('ملاحظة: $note');
}else if (type == 'debt_payment') {
  sign = '-';
  title = 'تسديد مديونية';
  amount = -_num(record['amount']);
  isIncome = false;
  final supplier = (record['supplier'] ?? '').toString().trim();
  if (supplier.isNotEmpty) lines.add('التاجر: $supplier');
  final source = (record['source'] ?? '').toString().trim();
  if (source.isNotEmpty) lines.add('اتدفع من: ${source == 'wallet' ? 'محفظة فودافون' : 'النقدية'}');
  if (note.isNotEmpty) lines.add('ملاحظة: $note');
}
else {
  sign = '-';
  final fromWallet = (record['fromWallet'] ?? false) as bool;

      title = fromWallet ? 'سحب من فودافون' : 'سحب من النقدية';
      amount = -_num(record['amount']);
      isIncome = false;
      final reason = (record['reason'] ?? '').toString().trim();
      if (reason.isNotEmpty) lines.add('السبب: $reason');
    }

    final color = isIncome ? positive : negative;
   
    


    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: brColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    date.isEmpty ? title : '$title · $date',
                    style: TextStyle(
                      color: txtColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  for (final l in lines) ...[
                    const SizedBox(height: 4),
                    Text(l,
                        style: TextStyle(
                            color: subColor, fontSize: 13, height: 1.4)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${_money(amount)}$sign',
              textDirection: TextDirection.ltr,
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16, color: color),
            ),
            if(isManager)
              GestureDetector(
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.only(right: 10, left: 2),
                  child: Text('×',
                      style: TextStyle(color: negative, fontSize: 20)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
//   class ShiftRow extends StatelessWidget {
//     final Map<String, dynamic> record;
//     final Color bg,brColor,txtColor,moneyColor;
//     const ShiftRow({super.key, required this.record, required this.bg, required this.brColor, required this.txtColor, required this.moneyColor});
//     @override
//     Widget build(BuildContext context) {
// return Container(
//           margin: const EdgeInsets.only(bottom: 6),
//         padding: const EdgeInsets.all(10),
//         decoration: dec(bgColor: bg, brColor: brColor),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(child:Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//         Text("title", style: TextStyle(color: txtColor, fontWeight: FontWeight.bold)),
//         const SizedBox(height: 2),
//         Text("sub", style: TextStyle(color: txtColor, fontSize: 12, height: 1.6)),
//       ]) ,),
//             Text("amount", style: TextStyle(fontWeight: FontWeight.bold, color: moneyColor)),
//             if (true)
//               GestureDetector(
//                 onTap: () {
//                   // Handle delete action
//                 },
//                 child: Padding(
//                     padding: const EdgeInsets.only(right: 8),
//                     child: Text('✕', style: TextStyle(color: txtColor, fontSize: 16))),
//               ),
//           ]

//         ),
// );
//     }}
