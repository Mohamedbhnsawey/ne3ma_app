import 'package:material_ui/material_ui.dart';

class Pal {
  final Color bg, card, tx, mu, br, ac, gr, rd;
  const Pal(this.bg, this.card, this.tx, this.mu, this.br, this.ac, this.gr, this.rd);
  static const light = Pal(Color(0xFFF6F4EF), Color(0xFFFFFFFF), Color(0xFF1D1B16), Color(0xFF7A756A),
      Color(0xFFE4DFD3), Color(0xFFB4501E), Color(0xFF2E7D4F), Color(0xFFC0392B));
  static const dark = Pal(Color(0xFF17150F), Color(0xFF221F17), Color(0xFFF1EDE2), Color(0xFFA29B8A),
      Color(0xFF38332A), Color(0xFFE0824D), Color(0xFF5FC08A), Color(0xFFEF7A6C));
}