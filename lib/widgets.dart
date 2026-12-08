import 'package:flutter/material.dart';

/// Text field with validation that exposes two ids for UI tests:
///  - `<id>`        the input itself (resource-id of the EditText)
///  - `<id>_error`  the validation error text (visible only when there is an error)
class AppTextField extends FormField<String> {
  AppTextField({
    super.key,
    required String id,
    required TextEditingController controller,
    required String label,
    String? Function(String value)? check,
    bool obscure = false,
    bool outlined = true,
    int? maxLines = 1,
    ValueChanged<String>? onChanged,
  }) : super(
          initialValue: controller.text,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (_) => check?.call(controller.text),
          builder: (state) {
            final errorColor = Theme.of(state.context).colorScheme.error;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  identifier: id,
                  child: TextField(
                    key: ValueKey(id),
                    controller: controller,
                    obscureText: obscure,
                    maxLines: maxLines,
                    decoration: InputDecoration(
                      labelText: label,
                      border: outlined ? const OutlineInputBorder() : null,
                      // zero-size error widget only switches the field to the red "error" state;
                      // the visible error text is rendered below with its own id
                      error: state.hasError ? const SizedBox.shrink() : null,
                    ),
                    onChanged: (v) {
                      state.didChange(v);
                      onChanged?.call(v);
                    },
                  ),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: Semantics(
                      identifier: '${id}_error',
                      child: Text(
                        state.errorText!,
                        key: ValueKey('${id}_error'),
                        style: TextStyle(color: errorColor, fontSize: 12),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
}
