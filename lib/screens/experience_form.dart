import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});
  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _category = TextEditingController();
  final _thumbnail = TextEditingController();
  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isCurrent = false;
  bool _submitting = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _category.dispose();
    _thumbnail.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label wajib diisi' : null;

  String? _optionalUrl(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https') || uri.host.isEmpty) {
      return 'Format URL thumbnail tidak valid';
    }
    return null;
  }

  Future<void> _pickDate({required bool start}) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: start ? (_startedAt ?? DateTime.now()) : (_endedAt ?? _startedAt ?? DateTime.now()),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (selected == null) return;
    setState(() {
      if (start) {
        _startedAt = selected;
        if (_endedAt != null && _endedAt!.isBefore(selected)) _endedAt = null;
      } else {
        _endedAt = selected;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _startedAt == null) return;
    if (!_isCurrent && _endedAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tanggal selesai wajib dipilih.')));
      return;
    }
    final loggedIn = await ensureLoggedIn(context);
    if (!mounted || !loggedIn) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;
    setState(() => _submitting = true);
    try {
      final experience = Experience(
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category.text.trim(),
        thumbnail: _thumbnail.text.trim(),
        startedAt: _startedAt!,
        endedAt: _isCurrent ? null : _endedAt,
      );
      await context.read<ApiClient>().createExperience(experience, token: token);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Experience berhasil ditambahkan'),
          content: const Text('Data experience sudah tersimpan.'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) await context.read<AuthState>().logout();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan experience (${error.statusCode}).')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  InputDecoration _decoration(String label) => InputDecoration(labelText: label, border: const OutlineInputBorder());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add Experience')),
    drawer: const LeftDrawer(),
    body: Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(controller: _title, decoration: _decoration('Title'), validator: (v) => _required(v, 'Title')),
            const SizedBox(height: 16),
            TextFormField(controller: _category, decoration: _decoration('Category'), validator: (v) => _required(v, 'Category')),
            const SizedBox(height: 16),
            TextFormField(controller: _description, maxLines: 4, decoration: _decoration('Description'), validator: (v) => _required(v, 'Description')),
            const SizedBox(height: 16),
            TextFormField(controller: _thumbnail, decoration: _decoration('Thumbnail URL (Optional)'), validator: _optionalUrl),
            const SizedBox(height: 16),
            _DateField(label: 'Tanggal Mulai', value: _startedAt, onTap: () => _pickDate(start: true), validator: (_) => _startedAt == null ? 'Tanggal mulai wajib dipilih' : null),
            const SizedBox(height: 8),
            CheckboxListTile(contentPadding: EdgeInsets.zero, title: const Text('Masih aktif'), value: _isCurrent, onChanged: (v) => setState(() { _isCurrent = v ?? false; if (_isCurrent) _endedAt = null; })),
            _DateField(label: 'Tanggal Selesai', value: _endedAt, enabled: !_isCurrent, onTap: () => _pickDate(start: false), validator: (_) => !_isCurrent && _endedAt == null ? 'Tanggal selesai wajib dipilih' : null),
            const SizedBox(height: 24),
            FilledButton(onPressed: _submitting ? null : _submit, child: _submitting ? const CircularProgressIndicator() : const Text('Simpan')),
          ],
        ),
      ),
    ),
  );
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onTap, required this.validator, this.enabled = true});
  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final String? Function(DateTime?) validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) => FormField<DateTime>(
    validator: validator,
    builder: (field) => InkWell(
      onTap: enabled ? onTap : null,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), errorText: field.errorText, enabled: enabled),
        child: Text(value == null ? 'Pilih tanggal' : '${value!.day.toString().padLeft(2, '0')}/${value!.month.toString().padLeft(2, '0')}/${value!.year}'),
      ),
    ),
  );
}
