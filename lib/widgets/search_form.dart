import 'package:material_ui/material_ui.dart';

/// Formulario de búsqueda validado (R7).
///
/// Valida con 3 reglas: no vacío, mínimo 2 caracteres y formato válido
/// (solo letras, espacios, guiones y apóstrofos).
class SearchForm extends StatefulWidget {
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;

  const SearchForm({
    super.key,
    required this.onSearch,
    required this.onClear,
  });

  @override
  State<SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<SearchForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {}); // Reconstruye para mostrar/ocultar el botón "Limpiar".
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSearch(_controller.text.trim());
    }
  }

  void _clear() {
    _controller.clear();
    widget.onClear();
  }

  String? _validate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Ingresa el nombre de un país';
    }
    if (text.length < 2) {
      return 'Escribe al menos 2 caracteres';
    }
    if (!RegExp(r"^[a-zA-ZÀ-ÿ\s\-']+$").hasMatch(text)) {
      return 'Solo se permiten letras y espacios';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Form(
        key: _formKey,
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onFieldSubmitted: (_) => _submit(),
                validator: _validate,
                decoration: InputDecoration(
                  hintText: 'Buscar país...',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: 'Limpiar',
                          onPressed: _clear,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.search),
              label: const Text('Buscar'),
            ),
          ],
        ),
      ),
    );
  }
}
