import 'package:flutter/material.dart';

class DatePickerField extends StatelessWidget {
  final DateTime? initialDate;
  final void Function(DateTime) onDateSelected;

  const DatePickerField({Key? key,
    required this.initialDate,
    required this.onDateSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: initialDate == null
          ? ''
          : '${initialDate!.day}/${initialDate!.month}/${initialDate!.year}',
    );

    return TextField(
      readOnly: true,
      controller: controller,
      decoration: const InputDecoration(
        hintText: 'dd/mm/yyyy',
        suffixIcon: Icon(Icons.calendar_today),
        border: OutlineInputBorder(),
      ),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: initialDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) onDateSelected(picked);
      },
    );
  }
}
