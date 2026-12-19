import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ne3ma/themes/themes.dart';
// import your Pal file here

class LogoutButton extends StatelessWidget {
  final Pal p;
  const LogoutButton({super.key, required this.p});

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: p.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: p.br),
          ),
          title: Text('تسجيل الخروج',
              style: TextStyle(
                  color: p.tx, fontSize: 16, fontWeight: FontWeight.bold)),
          content: Text('هل تريد تسجيل الخروج؟',
              style: TextStyle(color: p.mu, fontSize: 14)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('إلغاء', style: TextStyle(color: p.mu)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('خروج', style: TextStyle(color: p.rd)),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await FirebaseAuth.instance.signOut();
      // main() switches to LoginPage automatically
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _logout(context),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: p.card,
          border: Border.all(color: p.br),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.logout_rounded, size: 18, color: p.mu),
      ),
    );
  }
}
