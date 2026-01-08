import 'package:hive/hive.dart';
import 'package:expense_tracker/features/expenses/domain/expense.dart';

// Manual Hive TypeAdapter for Expense (no codegen required)
class ExpenseAdapter extends TypeAdapter<Expense> {
  @override
  final int typeId = 0;

  @override
  Expense read(BinaryReader reader) {
    final id = reader.readString();
    final title = reader.readString();
    final amount = reader.readDouble();
    final millis = reader.readInt();
    final date = DateTime.fromMillisecondsSinceEpoch(millis);
    final category = reader.readString();
    final hasNote = reader.readBool();
    final note = hasNote ? reader.readString() : null;
    return Expense(
      id: id,
      title: title,
      amount: amount,
      date: date,
      category: category,
      note: note,
    );
  }

  @override
  void write(BinaryWriter writer, Expense obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeDouble(obj.amount);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeString(obj.category);
    writer.writeBool(obj.note != null);
    if (obj.note != null) writer.writeString(obj.note!);
  }
}
