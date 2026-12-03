// Ditulis tangan, setara dengan keluaran `dart run build_runner build`
// untuk game_progress.dart (format sama seperti todo.g.dart di Modul 6).
// Jika kelak menambah hive_generator, file ini boleh dihapus lalu digenerate ulang.

part of 'game_progress.dart';

class GameProgressAdapter extends TypeAdapter<GameProgress> {
  @override
  final int typeId = 1;

  @override
  GameProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GameProgress(
      userId: fields[0] as String,
      played: (fields[1] as int?) ?? 0,
      bricks: (fields[2] as int?) ?? 0,
      score: (fields[3] as int?) ?? 0,
      best: (fields[4] as int?) ?? 0,
      updatedAt: fields[5] as int?,
      session: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, GameProgress obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.userId)
      ..writeByte(1)
      ..write(obj.played)
      ..writeByte(2)
      ..write(obj.bricks)
      ..writeByte(3)
      ..write(obj.score)
      ..writeByte(4)
      ..write(obj.best)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.session);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameProgressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
