import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../repository/model/model.dart';
import '../widgets/gender_select.dart';
import '../widgets/herkunft_select.dart';

class JugendlicherForm extends StatefulWidget {
  final FutureOr<void> Function(
    String name,
    Gender gender,
    DateTime birthDate,
    DateTime memberSince,
    String? pass,
    Herkunft herkunft,
  )?
  onSave;
  final Jugendlicher? initialJugendlicher;

  const JugendlicherForm({super.key, this.onSave, this.initialJugendlicher});

  @override
  State<JugendlicherForm> createState() => _JugendlicherFormState();
}

class _JugendlicherFormState extends State<JugendlicherForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  Gender? _selectedGender;
  DateTime? _birthDate;
  DateTime? _memberSince;
  Herkunft _herkunft = Herkunft.neu;
  final TextEditingController _passController = TextEditingController();

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialJugendlicher;
    if (initial != null) {
      _nameController.text = initial.name;
      _selectedGender = initial.gender;
      _birthDate = initial.birthDate;
      _memberSince = initial.memberSince;
      _herkunft = initial.herkunft;
      _passController.text = initial.pass ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(
                widget.initialJugendlicher != null
                    ? 'Jugendlichen bearbeiten'
                    : AppLocalizations.of(context)!.addNewJugendlicher,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.name(1),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppLocalizations.of(context)!.nameRequired;
                  }
                  return null;
                },
                controller: _nameController,
              ),
              const SizedBox(height: 20),
              GenderSelect(
                initialValue: _selectedGender,
                onChanged: (value) {
                  _selectedGender = value;
                },
              ),
              const SizedBox(height: 16),
              InputDatePickerFormField(
                initialDate: _birthDate,
                firstDate: widget.initialJugendlicher != null
                    ? DateTime(1900)
                    : DateTime.now().subtract(const Duration(days: 365 * 27)),
                lastDate: widget.initialJugendlicher != null
                    ? DateTime.now()
                    : DateTime.now().subtract(const Duration(days: 365 * 3)),
                fieldLabelText: AppLocalizations.of(context)!.birthdate,
                onDateSaved: (date) {
                  _birthDate = date;
                },
                acceptEmptyDate: false,

                errorFormatText: AppLocalizations.of(context)!.dateFormatError,
                errorInvalidText: AppLocalizations.of(
                  context,
                )!.dateInvalidError,
              ),
              const SizedBox(height: 16),
              InputDatePickerFormField(
                initialDate: _memberSince,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                fieldLabelText: AppLocalizations.of(context)!.memberSince,
                onDateSaved: (date) {
                  _memberSince = date;
                },
                acceptEmptyDate: false,
                errorFormatText: AppLocalizations.of(context)!.dateFormatError,
                errorInvalidText: AppLocalizations.of(
                  context,
                )!.dateInvalidError,
              ),
              const SizedBox(height: 16),
              HerkunftSelect(
                initialValue: _herkunft,
                onChanged: (value) {
                  if (value != null) _herkunft = value;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.optionalPass,
                ),
                controller: _passController,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: widget.onSave != null
                    ? () async {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          setState(() {
                            _loading = true;
                          });
                          await widget.onSave?.call(
                            _nameController.text,
                            _selectedGender!,
                            _birthDate!,
                            _memberSince!,
                            _passController.text.isEmpty
                                ? null
                                : _passController.text,
                            _herkunft,
                          );
                          if (mounted) {
                            setState(() {
                              _loading = false;
                            });
                          }
                        }
                      }
                    : null,
                child: Text(AppLocalizations.of(context)!.saveButton),
              ),
              if (_loading) ...[
                const SizedBox(height: 16),
                const CircularProgressIndicator(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
