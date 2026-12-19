import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ne3ma/themes/themes.dart';
// import your Pal file here

class AccountSettingsSheet extends StatefulWidget {
  final Pal p;
  const AccountSettingsSheet({super.key, required this.p});

  static Future<void> show(BuildContext context, Pal p) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AccountSettingsSheet(p: p),
    );
  }

  @override
  State<AccountSettingsSheet> createState() => _AccountSettingsSheetState();
}

class _AccountSettingsSheetState extends State<AccountSettingsSheet> {
  final _cur = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();

  bool _busy = false;
  bool _hide = true;
  String _msg = '';
  bool _ok = false;

  Pal get p => widget.p;

  @override
  void dispose() {
    for (final c in [_cur, _email, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  String _err(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return 'كلمة المرور الحالية غير صحيحة';
      case 'weak-password':
        return 'كلمة المرور ضعيفة (٦ أحرف على الأقل)';
      case 'email-already-in-use':
        return 'هذا البريد مستخدم بالفعل';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صحيح';
      case 'requires-recent-login':
        return 'سجل الدخول من جديد وحاول مرة أخرى';
      case 'too-many-requests':
        return 'محاولات كتير، جرب بعد شوية';
      case 'network-request-failed':
        return 'مفيش اتصال بالإنترنت';
      default:
        return 'حصل خطأ، حاول تاني';
    }
  }

  // Firebase requires a recent login for sensitive changes
  Future<User> _reauth() async {
    final user = FirebaseAuth.instance.currentUser!;
    final cred = EmailAuthProvider.credential(
        email: user.email!, password: _cur.text);
    await user.reauthenticateWithCredential(cred);
    return user;
  }

  Future<void> _run(Future<String> Function() job) async {
    if (_cur.text.isEmpty) {
      setState(() {
        _ok = false;
        _msg = 'اكتب كلمة المرور الحالية';
      });
      return;
    }
    setState(() {
      _busy = true;
      _msg = '';
    });
    try {
      final ok = await job();
      if (mounted) setState(() { _ok = true; _msg = ok; });
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() { _ok = false; _msg = _err(e); });
    } catch (_) {
      if (mounted) setState(() { _ok = false; _msg = 'حصل خطأ، حاول تاني'; });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeEmail() async {
    final e = _email.text.trim();
    if (e.isEmpty) {
      setState(() { _ok = false; _msg = 'اكتب البريد الجديد'; });
      return;
    }
    await _run(() async {
      final user = await _reauth();
      await user.verifyBeforeUpdateEmail(e);
      _email.clear();
      return 'تم إرسال رابط التأكيد إلى $e. اضغط عليه ليتغير البريد، '
          'وبعدها سجل الدخول بالبريد الجديد.';
    });
  }

  Future<void> _changePassword() async {
    if (_pass.text.length < 6) {
      setState(() { _ok = false; _msg = 'كلمة المرور الجديدة ٦ أحرف على الأقل'; });
      return;
    }
    if (_pass.text != _pass2.text) {
      setState(() { _ok = false; _msg = 'كلمتا المرور غير متطابقتين'; });
      return;
    }
    await _run(() async {
      final user = await _reauth();
      await user.updatePassword(_pass.text);
      _cur.clear();
      _pass.clear();
      _pass2.clear();
      return 'تم تغيير كلمة المرور';
    });
  }

  InputDecoration _deco(String hint, {Widget? suffix}) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: p.mu),
        filled: true,
        fillColor: p.bg,
        isDense: true,
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.all(12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: p.br)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: p.br)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: p.ac)),
      );

  Widget _lbl(String t) => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 6),
        child: Text(t, style: TextStyle(fontSize: 12, color: p.mu)),
      );

  Widget _btn(String t, VoidCallback f) => GestureDetector(
        onTap: _busy ? null : f,
        child: Container(
          alignment: Alignment.center,
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _busy ? p.ac.withOpacity(0.6) : p.ac,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _busy
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : Text(t,
                  style: const TextStyle(color: Colors.white, fontSize: 15)),
        ),
      );

  Widget _card(String title, List<Widget> kids) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.br),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style: TextStyle(
                    color: p.tx, fontWeight: FontWeight.bold, fontSize: 15)),
            ...kids,
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          left: 14,
          right: 14,
          top: 14,
          bottom: MediaQuery.of(context).viewInsets.bottom + 14,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('إعدادات الحساب',
                        style: TextStyle(
                            color: p.tx,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, color: p.mu),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(user?.email ?? '',
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.right,
                  style: TextStyle(color: p.mu, fontSize: 13)),

              _card('تأكيد الهوية', [
                _lbl('كلمة المرور الحالية'),
                TextField(
                  controller: _cur,
                  obscureText: _hide,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: p.tx, fontSize: 15),
                  decoration: _deco(
                    '••••••••',
                    suffix: IconButton(
                      icon: Icon(
                        _hide
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: p.mu,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _hide = !_hide),
                    ),
                  ),
                ),
              ]),

              _card('تغيير البريد الإلكتروني', [
                _lbl('البريد الجديد'),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: p.tx, fontSize: 15),
                  decoration: _deco('new@example.com'),
                ),
                _btn('تغيير البريد', _changeEmail),
              ]),

              _card('تغيير كلمة المرور', [
                _lbl('كلمة المرور الجديدة'),
                TextField(
                  controller: _pass,
                  obscureText: _hide,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: p.tx, fontSize: 15),
                  decoration: _deco('••••••••'),
                ),
                _lbl('تأكيد كلمة المرور الجديدة'),
                TextField(
                  controller: _pass2,
                  obscureText: _hide,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: p.tx, fontSize: 15),
                  decoration: _deco('••••••••'),
                ),
                _btn('تغيير كلمة المرور', _changePassword),
              ]),

              if (_msg.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_msg,
                      style: TextStyle(
                          color: _ok ? p.gr : p.rd, fontSize: 13, height: 1.5)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
class SettingsButton extends StatelessWidget {
  final Pal p;
  const SettingsButton({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AccountSettingsSheet.show(context, p),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: p.card,
          border: Border.all(color: p.br),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.settings_outlined, size: 18, color: p.mu),
      ),
    );
  }
}