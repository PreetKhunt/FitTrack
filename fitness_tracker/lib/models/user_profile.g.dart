// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 1;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfile(
      name: fields[0] as String,
      age: fields[1] as int,
      height: fields[2] as double,
      weight: fields[3] as double,
      dailyStepGoal: fields[4] as int,
      weeklyActiveMinutesGoal: fields[5] as int,
      sleepStart: fields[6] as String,
      sleepEnd: fields[7] as String,
      weeklyHeartGoal: fields[8] as int,
      gender: fields[9] as String,
      dateOfBirth: fields[10] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.age)
      ..writeByte(2)
      ..write(obj.height)
      ..writeByte(3)
      ..write(obj.weight)
      ..writeByte(4)
      ..write(obj.dailyStepGoal)
      ..writeByte(5)
      ..write(obj.weeklyActiveMinutesGoal)
      ..writeByte(6)
      ..write(obj.sleepStart)
      ..writeByte(7)
      ..write(obj.sleepEnd)
      ..writeByte(8)
      ..write(obj.weeklyHeartGoal)
      ..writeByte(9)
      ..write(obj.gender)
      ..writeByte(10)
      ..write(obj.dateOfBirth);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
