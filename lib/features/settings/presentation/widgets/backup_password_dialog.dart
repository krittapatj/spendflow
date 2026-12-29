import 'package:material_ui/material_ui.dart';

/// Null cancels the picker. Only an explicit unprotected export returns ''.
class BackupPasswordDialog extends StatefulWidget {
  const BackupPasswordDialog({super.key, required this.exporting});

  final bool exporting;

  @override
  State<BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<BackupPasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _protect = true;
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_protect) {
      Navigator.of(context).pop('');
    } else if (_form.currentState!.validate()) {
      Navigator.of(context).pop(_password.text);
    }
  }

  Widget _field({bool confirm = false}) {
    return TextFormField(
      key: Key(confirm ? 'confirm_backup_password' : 'backup_password'),
      controller: confirm ? _confirmation : _password,
      obscureText: _obscure,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.exporting && !confirm
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: widget.exporting && !confirm ? null : (_) => _submit(),
      decoration: InputDecoration(
        labelText: confirm ? 'ยืนยันรหัสผ่าน' : 'รหัสผ่านไฟล์สำรอง',
        errorMaxLines: 2,
        suffixIcon: confirm
            ? null
            : IconButton(
                tooltip: _obscure ? 'แสดงรหัสผ่าน' : 'ซ่อนรหัสผ่าน',
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
      ),
      validator: (value) {
        if (confirm) {
          return value == _password.text ? null : 'รหัสผ่านไม่ตรงกัน';
        }
        if (value == null || value.isEmpty) return 'กรุณาใส่รหัสผ่าน';
        if (widget.exporting && value.trim().runes.length < 12) {
          return 'ตั้งรหัสผ่านอย่างน้อย 12 ตัวอักษร';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(12),
      title: Text(widget.exporting ? 'ปกป้องไฟล์สำรอง' : 'ปลดล็อกไฟล์สำรอง'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.exporting)
              SwitchListTile(
                key: const Key('protect_backup'),
                contentPadding: EdgeInsets.zero,
                title: const Text('เข้ารหัสด้วยรหัสผ่าน'),
                value: _protect,
                onChanged: (enabled) => setState(() {
                  _protect = enabled;
                  _obscure = true;
                  _password.clear();
                  _confirmation.clear();
                }),
              ),
            if (_protect) ...[
              Text(
                widget.exporting
                    ? 'ตั้งรหัสผ่านอย่างน้อย 12 ตัวอักษรและเก็บไว้แยกจากไฟล์ หากลืมจะกู้คืนไฟล์นี้ไม่ได้'
                    : 'ใช้รหัสผ่านที่ตั้งไว้ตอนสำรองข้อมูล',
              ),
              const SizedBox(height: 16),
              _field(),
              if (widget.exporting) ...[
                const SizedBox(height: 12),
                _field(confirm: true),
              ],
            ] else
              Text(
                'ทุกคนที่มีไฟล์นี้สามารถอ่านข้อมูลการเงินทั้งหมดได้ ควรเก็บไว้ในที่ส่วนตัวเท่านั้น',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(
          key: const Key('continue_backup'),
          onPressed: _submit,
          child: Text(
            !_protect
                ? 'บันทึกโดยไม่เข้ารหัส'
                : widget.exporting
                ? 'เลือกที่บันทึก'
                : 'ปลดล็อก',
          ),
        ),
      ],
    );
  }
}
