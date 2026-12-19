import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ne3ma/themes/themes.dart';

// import your Pal file here

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;
  bool _hide = true;
  String _error = '';

  late Pal p;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  String _arabicError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'البريد الإلكتروني غير صحيح';
      case 'user-disabled':
        return 'تم إيقاف هذا الحساب';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'البريد أو كلمة المرور غير صحيحة';
      case 'too-many-requests':
        return 'محاولات كتير، جرب بعد شوية';
      case 'network-request-failed':
        return 'مفيش اتصال بالإنترنت';
      default:
        return 'حصل خطأ، حاول تاني';
    }
  }

  Future<void> _login() async {
    final email = _email.text.trim();
    final pass = _pass.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'اكتب البريد وكلمة المرور');
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: pass);
      // nothing else to do: authStateChanges in main() opens HomePage
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _arabicError(e));
    } catch (_) {
      if (mounted) setState(() => _error = 'حصل خطأ، حاول تاني');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
        padding: const EdgeInsets.only(top: 12, bottom: 6),
        child: Text(t, style: TextStyle(fontSize: 12, color: p.mu)),
      );

  @override
  Widget build(BuildContext context) {
    p = MediaQuery.of(context).platformBrightness == Brightness.dark
        ? Pal.dark
        : Pal.light;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Text('🍽️ حسابات المطعم',
                          style: TextStyle(
                              color: p.tx,
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: p.br),
                      ),
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('تسجيل الدخول',
                                style: TextStyle(
                                    color: p.tx,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                            _lbl('البريد الإلكتروني'),
                            TextField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              textDirection: TextDirection.ltr,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.next,
                              style: TextStyle(color: p.tx, fontSize: 15),
                              decoration: _deco('name@example.com'),
                            ),
                            _lbl('كلمة المرور'),
                            TextField(
                              controller: _pass,
                              obscureText: _hide,
                              textDirection: TextDirection.ltr,
                              autofillHints: const [AutofillHints.password],
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _login(),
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
                                  onPressed: () =>
                                      setState(() => _hide = !_hide),
                                ),
                              ),
                            ),
                            if (_error.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(_error,
                                  style: TextStyle(color: p.rd, fontSize: 13)),
                            ],
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: _loading ? null : _login,
                              child: Container(
                                alignment: Alignment.center,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _loading
                                      ? p.ac.withValues(alpha:  0.6)
                                      : p.ac,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white),
                                      )
                                    : const Text('دخول',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}