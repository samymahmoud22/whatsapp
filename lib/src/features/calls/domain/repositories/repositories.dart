import 'package:clone_whatsapp_round34/src/core/error/failure.dart';
import 'package:clone_whatsapp_round34/src/features/calls/domain/entities/entities.dart';
import 'package:dartz/dartz.dart';

abstract class CallsRepository {
  Future<Either<Failure, List<CallEntity>>> getCalls();
  Future<Either<Failure, void>> addCall(CallEntity call);
  Future<Either<Failure, void>> clearCalls();
}
