import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/features/employee/data/employee.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Max lengths of `MyProfileForm` in employee-service.
const contactMaxLength = {
  'phone': 30,
  'addressLine1': 255,
  'addressLine2': 255,
  'city': 100,
  'state': 100,
  'country': 100,
  'postalCode': 20,
  'emergencyName': 255,
  'emergencyRelationship': 50,
  'emergencyPhone': 30,
};

final _phonePattern = RegExp(r'^\+?[0-9 ()\-.]{6,30}$');

/// Edit my contact block (`PUT /employees/me/contact`, APP-BE-12): phone,
/// address and emergency contact. Identity, bank and job stay with HR.
class EditContactPage extends StatefulWidget {
  const EditContactPage({super.key});

  @override
  State<EditContactPage> createState() => _EditContactPageState();
}

class _EditContactPageState extends State<EditContactPage> {
  final _session = Get.find<SessionController>();
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final current = (_session.employee.value?.contact ?? const ContactInfo()).toMap();
    _fields = {for (final f in ContactInfo.fields) f: TextEditingController(text: current[f] ?? '')};
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save(AppLocalizations l) async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _session.updateContact(ContactInfo.fromMap({for (final e in _fields.entries) e.key: e.value.text}));
      Get.back();
      showError(l.contactSaved);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(String name, String label, AppLocalizations l,
      {TextInputType? keyboard, bool phone = false, int maxLines = 1}) {
    final max = contactMaxLength[name]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TestId(
        TestIds.contactField(name),
        child: TextFormField(
          controller: _fields[name],
          keyboardType: keyboard,
          maxLines: maxLines,
          decoration: appInputDecoration(label),
          validator: (v) {
            final value = v?.trim() ?? '';
            if (value.length > max) return l.tooLong('$max');
            if (phone && value.isNotEmpty && !_phonePattern.hasMatch(value)) return l.invalidPhone;
            return null;
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = _session.employee.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.editContact, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: e == null
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.noEmployeeProfile)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(e.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(l.identityManagedByHr),
                    ),
                    const SizedBox(height: 12),
                    _field('phone', l.phone, l, keyboard: TextInputType.phone, phone: true),
                    _field('addressLine1', l.addressLine1, l),
                    _field('addressLine2', l.addressLine2, l),
                    Row(children: [
                      Expanded(child: _field('city', l.city, l)),
                      const SizedBox(width: 10),
                      Expanded(child: _field('state', l.stateProvince, l)),
                    ]),
                    Row(children: [
                      Expanded(child: _field('country', l.country, l)),
                      const SizedBox(width: 10),
                      Expanded(child: _field('postalCode', l.postalCode, l)),
                    ]),
                    const SizedBox(height: 8),
                    Text(l.emergencyContact, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _field('emergencyName', l.emergencyName, l),
                    _field('emergencyRelationship', l.emergencyRelationship, l),
                    _field('emergencyPhone', l.emergencyPhone, l, keyboard: TextInputType.phone, phone: true),
                    if (_error != null)
                      TestId(TestIds.contactError,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                          )),
                    PrimaryButton(
                        label: l.save, loading: _saving, onPressed: () => _save(l), testId: TestIds.contactSave),
                  ],
                ),
              ),
            ),
    );
  }
}
