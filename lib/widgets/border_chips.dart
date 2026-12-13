import 'package:material_ui/material_ui.dart';

import '../models/country.dart';
import '../screens/country_detail_screen.dart';
import '../services/country_service.dart';

/// Fronteras de un país como chips. Al tocar uno se consulta el país vecino
/// por su código y se abre su detalle.
class BorderChips extends StatefulWidget {
  final List<String> borders;

  /// Servicio inyectable para las pruebas (`MockClient`).
  final CountryService? service;

  const BorderChips({super.key, required this.borders, this.service});

  @override
  State<BorderChips> createState() => _BorderChipsState();
}

class _BorderChipsState extends State<BorderChips> {
  late final CountryService _service = widget.service ?? CountryService();

  /// Código que se está consultando; null si no hay una consulta en curso.
  String? _loadingCode;

  Future<void> _open(String code) async {
    if (_loadingCode != null) return;
    setState(() => _loadingCode = code);

    Country? country;
    String? error;
    try {
      country = await _service.fetchByCode(code);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }
    if (!mounted) return;
    setState(() => _loadingCode = null);

    final found = country;
    if (found != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CountryDetailScreen(country: found)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'No se pudo abrir el país.'),
          action: SnackBarAction(
            label: 'Reintentar',
            onPressed: () => _open(code),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.borders.isEmpty) {
      return const Text('Sin fronteras terrestres');
    }
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final code in widget.borders)
          ActionChip(
            avatar: _loadingCode == code
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.flag_outlined, size: 18),
            label: Text(code),
            tooltip: 'Ver detalle de $code',
            onPressed: () => _open(code),
          ),
      ],
    );
  }
}
